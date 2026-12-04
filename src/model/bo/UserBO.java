package model.bo;

import java.util.List;
import model.bean.User;
import model.dao.UserDAO;

public class UserBO {
    private UserDAO userDAO = new UserDAO();

    public User checkLogin(String username, String password) {
        return userDAO.checkLogin(username, password);
    }

    public User getUserByUsername(String username) {
        return userDAO.getUserByUsername(username);
    }

    public boolean registerUser(User user) {
        return userDAO.registerUser(user);
    }

    public List<User> getAllUsers() {
        return userDAO.getAllUsers();
    }

    public boolean updateProfile(String username, String fullname, String address) {
        return userDAO.updateProfile(username, fullname, address);
    }

    public boolean changePassword(String username, String oldPassword, String newPassword) {
        return userDAO.changePassword(username, oldPassword, newPassword);
    }

    public boolean updateUserRoleAndStatus(String username, String role, boolean active) {
        return userDAO.updateUserRoleAndStatus(username, role, active);
    }

    public boolean createUserByAdmin(User user) {
        return userDAO.createUserByAdmin(user);
    }
}
