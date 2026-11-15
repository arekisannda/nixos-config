{ self, ... }:

rec {
  modulesDir = self.outPath + "/modules";
  featuresDir = modulesDir + "/features";

  addFeatures = featuresList: map (e: featuresDir + "/${e}.nix") featuresList;
}
