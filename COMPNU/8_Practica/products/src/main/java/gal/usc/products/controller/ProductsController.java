package gal.usc.products.controller;

import java.net.URI;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import gal.usc.products.model.Product;
import gal.usc.products.service.ProductsService;


@RestController
@RequestMapping("/products")
public class ProductsController{
    private final ProductsService products;

    public ProductsController(ProductsService products){this.products = products; }

    // GET /products[?maxPrice=20] -> 200 + lista (filtrada si hay maxPrice)
    @GetMapping
    public List<Product> get(@RequestParam(required = false) Double maxPrice) {
        return products.get(maxPrice);
    }

    // GET /products/{id} -> 200 o 404
    @GetMapping("/{id}")
    public ResponseEntity<Product> get(@PathVariable String id) {
        return products.get(id)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    // POST /products → 201 Created + Location
    @PostMapping
    public ResponseEntity<Product> create(@RequestBody Product product) {
        Product created = products.create(product);
        return ResponseEntity.created(URI.create("/products/" + created.getId())).body(created);
    }

    // PUT /products/{id} → 200 o 404
    @PutMapping("/{id}")
    public ResponseEntity<Product> update(@PathVariable String id, @RequestBody Product product) {
        return products.update(id, product)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    // DELETE /products/{id} → 204 No Content o 404
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable String id) {
        return products.delete(id)
            ? ResponseEntity.noContent().build()
            : ResponseEntity.notFound().build();
    }
}
