/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package model;

public class Admin {
    private String accountId;
    private String name;
    private String email;
    private String phone;
    private String password;

    public Admin() {}

    public Admin(String accountId, String name, String email, String phone, String password) {
        this.accountId = accountId;
        this.name = name;
        this.email = email;
        this.phone = phone;
        this.password = password;
    }

    public String getAccountId() { return accountId; }
    public void setAccountId(String accountId) { this.accountId = accountId; }
    
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
}
