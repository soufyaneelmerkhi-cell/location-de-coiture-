package msm;

import java.sql.*;
import java.util.*;

final class Db {
    final Connection connection;

    Db(Connection connection) {
        this.connection = connection;
    }

    private PreparedStatement prepare(String sql, Object... args) throws SQLException {
        PreparedStatement statement = connection.prepareStatement(sql);
        for (int i=0; i<args.length; i++) statement.setObject(i+1, args[i]);
        return statement;
    }

    List<Map<String,Object>> list(String sql, Object... args) throws SQLException {
        List<Map<String,Object>> rows = new ArrayList<>();
        try (PreparedStatement st = prepare(sql,args); ResultSet rs = st.executeQuery()) {
            ResultSetMetaData meta = rs.getMetaData();
            while (rs.next()) {
                Map<String,Object> row = new LinkedHashMap<>();
                for (int i=1; i<=meta.getColumnCount(); i++)
                    row.put(meta.getColumnLabel(i), rs.getObject(i));
                rows.add(row);
            }
        }
        return rows;
    }

    Map<String,Object> one(String sql, Object... args) throws SQLException {
        var rows = list(sql,args);
        if (rows.isEmpty()) throw new IllegalArgumentException("Élément introuvable.");
        return rows.get(0);
    }

    void execute(String sql, Object... args) throws SQLException {
        try (PreparedStatement st = prepare(sql,args)) {
            if (st.executeUpdate()==0) throw new IllegalArgumentException("Élément introuvable.");
        }
    }
}
