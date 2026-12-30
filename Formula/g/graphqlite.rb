class Graphqlite < Formula
  desc "SQLite graph database extension"
  homepage "https://colliery-io.github.io/graphqlite/"
  url "https://github.com/colliery-io/graphqlite/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "6aa18b87051c9d74a216ed0b8441edbd76d334817597262495cab1c89c15a0d6"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c36692bc40234779514060d7eddf0310463a17b8a1eec5a7f160574cb762a7a1"
    sha256 cellar: :any, arm64_golden_gate: "62d45131cdee1fe7a36cb412ed10ee76ea42c6a76f8470f57fe995d7aa2bf3b7"
    sha256 cellar: :any, arm64_tahoe:       "ecc639afb9e97ff535dedd2613b965ff9a6b988cdfcbd7176ba5190634942aec"
    sha256 cellar: :any, arm64_sequoia:     "7e9bc464cde8ad66190e158292ed7d92615b019d0fbf87f99c276ad248fe937f"
    sha256 cellar: :any, arm64_linux:       "070887a364aadd740fb266ad5a0ef211a7ea9bc436f787da00c050b5908efe38"
    sha256 cellar: :any, x86_64_linux:      "1bb3fa601fe0801b28e8b347dd565ca0e216f44b5bed2296e0c79b601c2469ef"
  end

  depends_on "bison" => :build # macOS bison is too old
  depends_on "sqlite"          # macOS sqlite can't load extensions

  uses_from_macos "flex" => :build

  deny_network_access!

  def install
    system "make", "extension", "RELEASE=1"
    lib_ext = OS.mac? ? "dylib" : "so"
    (lib/"sqlite").install "build/graphqlite.#{lib_ext}"
  end

  def caveats
    <<~EOS
      The SQLite extension is installed in #{opt_lib}/sqlite.
      To load it in the SQLite CLI:
        .load #{opt_lib}/sqlite/graphqlite
    EOS
  end

  test do
    sql = <<~SQL
      .load #{opt_lib}/sqlite/graphqlite
      -- Create people
      SELECT cypher('CREATE (a:Person {name: "Alice", age: 30})');
      SELECT cypher('CREATE (b:Person {name: "Bob", age: 25})');
      SELECT cypher('CREATE (c:Person {name: "Charlie", age: 35})');

      -- Create relationships
      SELECT cypher('
          MATCH (a:Person {name: "Alice"}), (b:Person {name: "Bob"})
          CREATE (a)-[:KNOWS]->(b)
      ');
      SELECT cypher('
          MATCH (b:Person {name: "Bob"}), (c:Person {name: "Charlie"})
          CREATE (b)-[:KNOWS]->(c)
      ');

      -- Query friends of friends
      SELECT cypher('
          MATCH (a:Person {name: "Alice"})-[:KNOWS]->()-[:KNOWS]->(fof)
          RETURN fof.name
      ');
    SQL
    assert_match '{"fof.name": "Charlie"}', pipe_output("#{formula_opt_bin("sqlite")}/sqlite3", sql)
  end
end
