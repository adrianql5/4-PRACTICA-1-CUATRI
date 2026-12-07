package gal.usc.users.service;

import java.util.List;
import java.util.Optional;
import org.springframework.stereotype.Service;
import gal.usc.users.model.User;
import gal.usc.users.repository.UserRepository;

@Service
public class UsersService{
    private final UserRepository repository;

    public UsersService(UserRepository repository){
        this.repository = repository;
    }

    public List<User> get(){
        return repository.findAll();
    }

    public Optional<User> get(String username) {
        return repository.findById(username);
    }

    public Optional<User> create(User user) {
        if (repository.existsById(user.getUsername()))
            return Optional.empty(); 
        return Optional.of(repository.insert(user));
    }

    public Optional<User> update(String username, User user) {
        if (!repository.existsById(username))
            return Optional.empty();
        user.setUsername(username); 
        return Optional.of(repository.save(user));
    }

    public boolean delete(String username) {
        if (!repository.existsById(username)) return false;
        repository.deleteById(username);
        return true;
    }
}