package gal.usc.users.model;

import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.mapping.Document;

@Document(collection = "users")
public class User{
    @Id private String username;
    private String email;
    private String name;

    public User(){}
    public User(String username, String email, String name){
        this.username =username;
        this.email=email;
        this.name=name;
    }

    public String getUsername() { return username; }
    public void setUsername(String u) { this.username = u; }
    public String getEmail() { return email; }
    public void setEmail(String e) { this.email = e; }
    public String getName() { return name; }
    public void setName(String n) { this.name = n; }

}