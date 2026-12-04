package model.bean;

import java.io.Serializable;

public class User implements Serializable {
    private static final long serialVersionUID = 1L;

    private String username;
    private String password;
    private String fullname;
    private String address;
    private String role;
    private boolean active = true;

    public User() {}

    public User(String username, String password, String fullname, String address, String role) {
        this(username, password, fullname, address, role, true);
    }

    public User(String username, String password, String fullname, String address, String role, boolean active) {
        this.username = username;
        this.password = password;
        this.fullname = fullname;
        this.address = address;
        this.role = role;
        this.active = active;
    }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getFullname() { return fullname; }
    public void setFullname(String fullname) { this.fullname = fullname; }
    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }
    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }
    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }

    public boolean isAdmin() {
        return "ADMIN".equalsIgnoreCase(role);
    }

    public boolean isCustomer() {
        return "CUSTOMER".equalsIgnoreCase(role);
    }

    public String getRoleLabel() {
        if (isAdmin()) return "Quản trị viên (ADMIN)";
        return "Khách hàng (CUSTOMER)";
    }
}
