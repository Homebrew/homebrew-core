class CypherShell < Formula
  desc "Command-line shell where you can execute Cypher against Neo4j"
  homepage "https://neo4j.com"
  url "https://dist.neo4j.org/cypher-shell/cypher-shell-2026.11.0.zip"
  sha256 "ec5457c373cd58b7bdf40c322fd4ec1447af79c6d754094fb4c70a26df3b5777"
  license "GPL-3.0-only"
  version_scheme 1
  compatibility_version 1

  livecheck do
    url "https://neo4j.com/deployment-center/"
    regex(/href=.*?cypher-shell[._-]v?(\d+(?:\.\d+)+)\.zip/i)
  end

  bottle do
    manifest_sha256 "e8b3c7d96b978070f0516d49cf54f451d3585415d8ae5b7ef7db600ae39a0cb7"
    sha256 cellar: :any_skip_relocation, all: "2717e68d5bc4f39c42602afa1780f7f13cb0e89a70c13b9254447a598f567b1d"
  end

  depends_on "openjdk@21"

  deny_network_access!

  def install
    libexec.install Dir["*"]
    (bin/"cypher-shell").write_env_script libexec/"bin/cypher-shell", Language::Java.overridable_java_home_env("21")
  end

  test do
    refute_match "unsupported version of the Java runtime", shell_output("#{bin}/cypher-shell -h 2>&1", 1)
    # The connection will fail and print the name of the host
    assert_match "doesntexist", shell_output("#{bin}/cypher-shell -a bolt://doesntexist 2>&1", 1)
  end
end
