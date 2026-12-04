
package db;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class dbconfig {
    
    public Connection getConnection() {
        try {
           
            Class.forName("com.mysql.jdbc.Driver");
            
            
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/blood", "root", "");
            
          
            return con;
        } 
        catch (ClassNotFoundException | SQLException e) {
          
            System.out.println(e);
        }
     
        return null;
    }
}