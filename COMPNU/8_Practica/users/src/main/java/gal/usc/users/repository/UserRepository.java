package gal.usc.users.repository;

import org.springframework.data.mongodb.repository.MongoRepository;
import gal.usc.users.model.User;

public interface UserRepository extends MongoRepository<User, String>{}