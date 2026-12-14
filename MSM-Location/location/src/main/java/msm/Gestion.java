package msm;

import java.math.BigDecimal;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.*;
import org.mindrot.jbcrypt.BCrypt;
import jakarta.servlet.http.HttpServletRequest;

final class Gestion {
    private final Db db;
    private final HttpServletRequest req;
    private final String page;
    private final boolean admin;
    private final int user;
    private final Object client;

    Gestion(Db db, HttpServletRequest req, Map<String,Object> compte) {
        this.db = db;
        this.req = req;
        page = req.getServletPath().substring(1);
        admin = "ADMIN".equals(compte.get("role"));
        user = (int)compte.get("id");
        client = compte.get("client_id");
        req.setAttribute("admin",admin);
        req.setAttribute("page",page);
    }

    private String table() {
        return switch(page) {
            case "categories" -> "categorie";
            case "clients" -> "client";
            case "vehicles" -> "vehicule";
            case "users" -> "utilisateur";
            case "rentals" -> "location_auto";
            default -> throw new IllegalArgumentException("Page inconnue.");
        };
    }

    private String value(String key) {
        return Objects.toString(req.getParameter(key),"").trim();
    }

    private String required(String key) {
        String s = value(key);
        if (s.isEmpty()) throw new IllegalArgumentException("Complétez les champs obligatoires.");
        return s;
    }

    private int number(String key) {
        return Integer.parseInt(required(key));
    }

    private int id() {
        return value("id").isEmpty() ? 0 : number("id");
    }

    private String rentals() {
        return "SELECT l.*, concat(c.prenom,' ',c.nom) AS client, " +
          "concat(v.marque,' ',v.modele,' / ',v.immatriculation) AS vehicule " +
          "FROM location_auto l JOIN client c ON c.id=l.client_id JOIN vehicule v ON v.id=l.vehicule_id " +
          (admin ? "" : "WHERE l.client_id=? ") + "ORDER BY l.id DESC";
    }

    String view() throws SQLException {
        Object[] params = admin ? new Object[0] : new Object[]{client};
        if (page.equals("dashboard")) {
            req.setAttribute("stats",db.one("SELECT COUNT(*) AS total, " +
              "COUNT(CASE WHEN statut IN ('RESERVEE','EN_COURS') THEN 1 END) AS actives, " +
              "COALESCE(SUM(CASE WHEN statut='TERMINEE' THEN montant END),0) AS revenu FROM location_auto " +
              (admin ? "" : "WHERE client_id=?"),params));
            req.setAttribute("rows",db.list(rentals()+" LIMIT 5",params));
            return "dashboard";
        }
        if (page.equals("vehicles"))
            req.setAttribute("categories",db.list("SELECT id,libelle FROM categorie ORDER BY libelle"));
        if (value("action").equals("form")) {
            if (id()!=0) {
                String fields = page.equals("users") ? "id,login,role,client_id" : "*";
                req.setAttribute("item",db.one("SELECT "+fields+" FROM "+table()+" WHERE id=?",id()));
            }
            if (page.equals("users") || (page.equals("rentals") && admin))
                req.setAttribute("clients",db.list("SELECT id,concat(prenom,' ',nom,' / ',permis) AS libelle FROM client ORDER BY nom"));
            if (page.equals("rentals"))
                req.setAttribute("vehicles",db.list("SELECT v.id,concat(marque,' ',modele,' / ',immatriculation,' / ',tarif,' DH par jour') AS libelle " +
                  "FROM vehicule v JOIN categorie c ON c.id=v.categorie_id WHERE v.statut='DISPONIBLE' OR v.id=(SELECT vehicule_id FROM location_auto WHERE id=?)",id()));
            return page+"/form";
        }
        var rows = switch(page) {
            case "vehicles" -> db.list("SELECT v.*,c.libelle,c.tarif,c.photo FROM vehicule v JOIN categorie c ON c.id=v.categorie_id " +
              "WHERE concat(marque,' ',modele,' ',immatriculation) LIKE ? AND (?='' OR v.categorie_id=?) ORDER BY marque",
              "%"+value("marque")+"%",value("categorieId"),value("categorieId"));
            case "users" -> db.list("SELECT u.id,u.login,u.role,concat(c.prenom,' ',c.nom) AS client FROM utilisateur u LEFT JOIN client c ON c.id=u.client_id");
            case "rentals" -> db.list(rentals(),params);
            default -> db.list("SELECT * FROM "+table()+" ORDER BY id DESC");
        };
        req.setAttribute("rows",rows);
        return page+"/list";
    }

    // Les noms de colonnes viennent exclusivement du code.
    private void save(String fields,Object... values) throws SQLException {
        String[] cols = fields.split(",");
        if (id()==0) {
            String marks = String.join(",", Collections.nCopies(cols.length,"?"));
            db.execute("INSERT INTO "+table()+" ("+fields+") VALUES ("+marks+")",values);
        } else {
            Object[] args = Arrays.copyOf(values,values.length+1);
            args[values.length] = id();
            db.execute("UPDATE "+table()+" SET "+String.join("=?,",cols)+"=? WHERE id=?",args);
        }
    }

    void change() throws SQLException {
        if (page.equals("users") && id()==user)
            throw new IllegalArgumentException("Vous ne pouvez pas modifier votre propre compte ici.");
        if (page.equals("rentals") && value("action").equals("cancel")) {
            db.execute("UPDATE location_auto SET statut='ANNULEE' WHERE id=? AND statut='RESERVEE' AND (? OR client_id=?)",id(),admin,client);
            return;
        }
        if (value("action").equals("delete") && admin) {
            db.execute("DELETE FROM "+table()+" WHERE id=?",id());
            return;
        }
        if (!value("action").equals("save")) throw new IllegalArgumentException("Action inconnue.");
        switch(page) {
            case "categories" -> {
                BigDecimal tarif = new BigDecimal(required("tarif"));
                if (tarif.signum()<=0 || tarif.scale()>2) throw new IllegalArgumentException("Tarif incorrect.");
                save("libelle,tarif",required("libelle"),tarif);
            }
            case "clients" -> save("prenom,nom,email,telephone,adresse,permis",
                required("prenom"),required("nom"),required("email"),required("telephone"),required("adresse"),required("permis"));
            case "vehicles" -> {
                int annee = number("annee");
                if (annee<1886 || annee>LocalDate.now().getYear()+1) throw new IllegalArgumentException("Année incorrecte.");
                save("immatriculation,marque,modele,annee,categorie_id,statut",required("immatriculation"),
                    required("marque"),required("modele"),annee,number("categorie_id"),required("statut"));
            }
            case "users" -> {
                String role = required("role");
                Integer lien = role.equals("ADMIN") ? null : number("client_id");
                String password = Objects.toString(req.getParameter("password"),"");
                if (id()!=0 && password.isEmpty()) save("login,role,client_id",required("login"),role,lien);
                else {
                    if (password.length()<8 || password.getBytes(java.nio.charset.StandardCharsets.UTF_8).length>72)
                        throw new IllegalArgumentException("Mot de passe de 8 caractères minimum et 72 octets maximum.");
                    save("login,role,client_id,empreinte",required("login"),role,lien,BCrypt.hashpw(password,BCrypt.gensalt()));
                }
            }
            case "rentals" -> reserve();
            default -> throw new IllegalArgumentException("Action inconnue.");
        }
    }

    private void reserve() throws SQLException {
        int v = number("vehicule_id");
        LocalDate debut = LocalDate.parse(required("debut"));
        LocalDate fin = LocalDate.parse(required("fin"));
        String statut = admin ? required("statut") : "RESERVEE";
        if (fin.isBefore(debut) || debut.getYear()<1000 || fin.getYear()>9999 || (!admin && debut.isBefore(LocalDate.now())))
            throw new IllegalArgumentException("Vérifiez les dates de la location.");
        // Le verrou est gardé jusqu’au commit pour éviter deux réservations simultanées.
        var voiture = db.one("SELECT v.statut,c.tarif FROM vehicule v JOIN categorie c ON v.categorie_id=c.id WHERE v.id=? FOR UPDATE",v);
        if (!statut.equals("ANNULEE")) {
            if (!statut.equals("TERMINEE") && !"DISPONIBLE".equals(voiture.get("statut")))
                throw new IllegalArgumentException("Ce véhicule est en maintenance.");
            if (!db.list("SELECT id FROM location_auto WHERE vehicule_id=? AND id<>? AND statut<>'ANNULEE' AND debut<=? AND fin>=? FOR UPDATE",
                   v,id(),fin,debut).isEmpty())
                throw new IllegalArgumentException("Ce véhicule est déjà réservé sur cette période.");
        }
        Object tarif = voiture.get("tarif");
        if (id()!=0) {
            var ancien = db.one("SELECT vehicule_id,tarif FROM location_auto WHERE id=? FOR UPDATE",id());
            if (ancien.get("vehicule_id").equals(v)) tarif = ancien.get("tarif");
        }
        save("client_id,vehicule_id,debut,fin,tarif,statut",admin ? number("client_id") : client,v,debut,fin,tarif,statut);
    }
}
