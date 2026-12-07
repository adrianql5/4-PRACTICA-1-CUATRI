package gal.usc.users.controller;

import java.net.URI;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import gal.usc.users.model.User;
import gal.usc.users.service.UsersService;


@RestController
@RequestMapping("/users")
public class UsersController{
    private final UsersService users;

    public UsersController(UsersService users){this.users = users; }

    // Get /users -> 200 + lista vacía
    @GetMapping 
    public ResponseEntity<List<User>> get(){
      return ResponseEntity.ok().header("X-Version","v2").body(users.get());
    }

    // GET /users/{username} -> 200 o 404
    @GetMapping("/{username}")
    public ResponseEntity<User> get(@PathVariable String username) {
        return users.get(username)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    // POST /users → 201 Created + Location, 400 sin username, o 409 Conflict
    @PostMapping
    public ResponseEntity<User> create(@RequestBody User user) {
        if (user.getUsername() == null || user.getUsername().isBlank())
            return ResponseEntity.badRequest().build();
        return users.create(user)
        .map(u -> ResponseEntity.created(URI.create("/users/" + u.getUsername())).body(u))
        .orElse(ResponseEntity.status(HttpStatus.CONFLICT).build());
    }

    // PUT /users/{username} → 200 o 404
    @PutMapping("/{username}")
    public ResponseEntity<User> update(@PathVariable String username, @RequestBody User user) {
        return users.update(username, user)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    // DELETE /users/{username} → 204 No Content o 404
    @DeleteMapping("/{username}")
    public ResponseEntity<Void> delete(@PathVariable String username) {
        return users.delete(username)
            ? ResponseEntity.noContent().build()
            : ResponseEntity.notFound().build();
    }
}
