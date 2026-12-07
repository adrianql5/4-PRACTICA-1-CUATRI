package gal.usc.products.repository;

import java.util.List;
import org.springframework.data.mongodb.repository.MongoRepository;
import gal.usc.products.model.Product;

public interface ProductRepository extends MongoRepository<Product, String>{
    List<Product> findByPriceLessThanEqual(double maxPrice);
}
