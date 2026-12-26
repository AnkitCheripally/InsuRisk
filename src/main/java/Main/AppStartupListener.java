package Main;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;

import DatabaseManager.DatabaseManager;

@WebListener
public class AppStartupListener implements ServletContextListener {

    private DatabaseManager dbManager;

    public AppStartupListener() {
        dbManager = new DatabaseManager(); //  DatabaseManager implements DatabaseManagerInterface
    }

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        dbManager.createTables(); // Create tables when the application starts
        System.out.println("Database tables created.");
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        // Any cleanup code, if needed
    }
}
