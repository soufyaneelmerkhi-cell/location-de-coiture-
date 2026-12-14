package msm;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.*;
import java.sql.*;
import java.util.*;
import org.mindrot.jbcrypt.BCrypt;
import org.apache.tomcat.jdbc.pool.DataSource;

@WebServlet({"/login","/logout","/dashboard","/vehicles","/categories","/clients","/rentals","/users"})
public class Application extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final DataSource pool = new DataSource();

    public void init() throws ServletException {
        Properties p = new Properties();
        try (var file = getClass().getResourceAsStream("/db.properties")) {
            p.load(file);
            pool.setUrl(System.getProperty("msm.url",p.getProperty("url")));
            pool.setUsername(p.getProperty("user"));
            pool.setPassword(p.getProperty("password"));
            pool.setDriverClassName("com.mysql.cj.jdbc.Driver");
            pool.setInitialSize(0);
            pool.setMinIdle(0);
            pool.setMaxActive(10);
            pool.setMaxIdle(5);
            pool.setTestOnBorrow(true);
            pool.setValidationQuery("SELECT 1");
        } catch (Exception e) {
            throw new ServletException("Vérifiez db.properties",e);
        }
    }

    public void destroy() { pool.close(); }

    protected void doGet(HttpServletRequest req,HttpServletResponse res) throws IOException,ServletException {
        handle(req,res,false);
    }

    protected void doPost(HttpServletRequest req,HttpServletResponse res) throws IOException,ServletException {
        handle(req,res,true);
    }

    private void handle(HttpServletRequest req,HttpServletResponse res,boolean post) throws IOException,ServletException {
        req.setCharacterEncoding("UTF-8");
        res.setHeader("Cache-Control","no-store");
        String path = req.getServletPath();
        String root = req.getContextPath();
        HttpSession s = req.getSession();
        if (s.getAttribute("token")==null) s.setAttribute("token",UUID.randomUUID().toString());
        if (post && !s.getAttribute("token").equals(req.getParameter("token"))) {
            res.sendError(403);
            return;
        }
        if (path.equals("/logout")) {
            if (post) s.invalidate();
            res.sendRedirect(root+"/login");
            return;
        }
        boolean login = path.equals("/login");
        if (login && !post) {
            render(req,res,"login");
            return;
        }
        if (!login && s.getAttribute("uid")==null) {
            res.sendRedirect(root+"/login");
            return;
        }
        String view;
        try (Connection con = pool.getConnection()) {
            Db db = new Db(con);
            if (login) {
                var users = db.list("SELECT id,empreinte FROM utilisateur WHERE login=?",req.getParameter("login"));
                if (!users.isEmpty() && BCrypt.checkpw(Objects.toString(req.getParameter("password"),""),(String)users.get(0).get("empreinte"))) {
                    req.changeSessionId();
                    s.setAttribute("uid",users.get(0).get("id"));
                    res.sendRedirect(root+"/dashboard");
                    return;
                }
                req.setAttribute("error","Identifiant ou mot de passe incorrect.");
                view = "login";
            } else {
                var users = db.list("SELECT id,login,role,client_id FROM utilisateur WHERE id=?",s.getAttribute("uid"));
                if (users.isEmpty()) {
                    s.invalidate();
                    res.sendRedirect(root+"/login");
                    return;
                }
                var compte = users.get(0);
                boolean form = "form".equals(req.getParameter("action"));
                boolean cancel = "cancel".equals(req.getParameter("action"));
                boolean create = Objects.toString(req.getParameter("id"),"").isBlank();
                if (!"ADMIN".equals(compte.get("role"))) {
                    boolean publicList = !post && !form && (path.equals("/dashboard") || path.equals("/vehicles"));
                    boolean own = path.equals("/rentals") && ((!post && !form) || create || (post && cancel));
                    if (!publicList && !own) {
                        res.sendError(403);
                        return;
                    }
                }
                Gestion gestion = new Gestion(db,req,compte);
                if (post) {
                    con.setAutoCommit(false);
                    try {
                        gestion.change();
                        con.commit();
                        s.setAttribute("ok","Modification enregistrée.");
                    } catch (SQLException | RuntimeException e) {
                        con.rollback();
                        throw e;
                    } finally {
                        con.setAutoCommit(true);
                    }
                    res.sendRedirect(root+path);
                    return;
                }
                view = gestion.view();
            }
        } catch (SQLException e) {
            log("Erreur MySQL",e);
            if (post && !login && e.getSQLState()!=null && e.getSQLState().startsWith("23")) {
                s.setAttribute("error","Doublon ou fiche liée à un autre enregistrement. Vérifiez les données.");
                res.sendRedirect(root+path);
                return;
            }
            res.setStatus(500);
            req.setAttribute("error","Erreur MySQL. Vérifiez la configuration, les données saisies et la console Tomcat.");
            view = "error";
        } catch (IllegalArgumentException | java.time.DateTimeException e) {
            String msg = e.getClass()==IllegalArgumentException.class ? e.getMessage() : "Vérifiez les nombres et les dates.";
            s.setAttribute("error",msg);
            res.sendRedirect(root+path);
            return;
        }
        render(req,res,view);
    }

    private void render(HttpServletRequest req,HttpServletResponse res,String view) throws IOException,ServletException {
        req.getRequestDispatcher("/WEB-INF/views/"+view+".jsp").forward(req,res);
    }
}

