package gal.usc.products.service;

import java.util.List;
import java.util.Optional;
import org.springframework.stereotype.Service;
import gal.usc.products.model.Product;
import gal.usc.products.repository.ProductRepository;

@Service
public class ProductsService{
    private final ProductRepository repository;

    public ProductsService(ProductRepository repository){
        this.repository = repository;
    }

    public List<Product> get(Double maxPrice){
        return maxPrice == null
            ? repository.findAll()
            : repository.findByPriceLessThanEqual(maxPrice);
    }

    public Optional<Product> get(String id) {
        return repository.findById(id);
    }

    public Product create(Product product) {
        product.setId(null); // el id lo genera Mongo
        return repository.insert(product);
    }

    public Optional<Product> update(String id, Product product) {
        if (!repository.existsById(id))
            return Optional.empty();
        product.setId(id);
        return Optional.of(repository.save(product));
    }

    public boolean delete(String id) {
        if (!repository.existsById(id)) return false;
        repository.deleteById(id);
        return true;
    }
}
