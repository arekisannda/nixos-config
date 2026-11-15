{ self, ... }:

rec {
  usersDir = self.outPath + "/users";

  addUsers = usersList: map (u: usersDir + "/${u}/default.nix") usersList;
}
