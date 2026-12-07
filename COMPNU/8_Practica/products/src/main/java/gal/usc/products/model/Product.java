package gal.usc.products.model;

import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.mapping.Document;

@Document(collection = "products")
public class Product{
    @Id private String id; // si es null al guardar, Mongo genera un ObjectId
    private String name;
    private String description;
    private double price;
    private int stock;

    public Product(){}
    public Product(String name, String description, double price, int stock){
        this.name=name;
        this.description=description;
        this.price=price;
        this.stock=stock;
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getName() { return name; }
    public void setName(String n) { this.name = n; }
    public String getDescription() { return description; }
    public void setDescription(String d) { this.description = d; }
    public double getPrice() { return price; }
    public void setPrice(double p) { this.price = p; }
    public int getStock() { return stock; }
    public void setStock(int s) { this.stock = s; }

}
