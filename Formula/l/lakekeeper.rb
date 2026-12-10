class Lakekeeper < Formula
  desc "Apache Iceberg REST Catalog"
  homepage "https://docs.lakekeeper.io"
  url "https://github.com/lakekeeper/lakekeeper/archive/refs/tags/v0.15.2.tar.gz"
  sha256 "fc4345f29ce68fe2359732b2234dbfe46c08b96201f05251cb2b42b1d229fa5a"
  license "Apache-2.0"
  head "https://github.com/lakekeeper/lakekeeper.git", branch: "main"

  bottle do
    manifest_sha256 "8bf7a5a8d691e9585ad6f6a1f9793e80dbf5e813213e086c6252edbb2868bb15"
    sha256 cellar: :any, arm64_golden_gate: "297a5d361b6d7e8fbfc1b8f6bcf64480cdc48041a7bbe0eaf615ffdd2906a8d3"
    sha256 cellar: :any, arm64_tahoe:       "b44090e75b963c6c53f3620ebce3157ec50698644887aff5fbb9d61308aefe7e"
    sha256 cellar: :any, arm64_sequoia:     "bbe9a5247a7602489ddb149d0eafa9c972f95b41d5909df1eb87ecc41c7323cc"
    sha256 cellar: :any, arm64_linux:       "6428f31177dbd02b65b78908fa8ea18b335a96f1f6f4f9f359158aa59cb24385"
    sha256 cellar: :any, x86_64_linux:      "d5c0f46785817c642c9f3843ef7ff04c6271959ce059db66ceb2c6c22f148f87"
  end

  depends_on "cmake" => :build
  depends_on "rust" => :build
  depends_on "postgresql@19" => :test
  depends_on "openssl@4"

  uses_from_macos "llvm" => :build # for libclang

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix

    system "cargo", "install", *std_cargo_args(path: "crates/lakekeeper-bin")
  end

  test do
    ENV["LC_ALL"] = "C"
    ENV["PGDATA"] = testpath/"test"

    postgresql = dep("postgresql").name
    pg_ctl = formula_opt_bin(postgresql)/"pg_ctl"
    port = free_port

    system pg_ctl, "initdb", "--options=-E UTF-8 -U postgres -c port=#{port}"
    system pg_ctl, "start", "--log=#{testpath}/log"

    with_env(LAKEKEEPER__PG_DATABASE_URL_WRITE: "postgres://postgres@localhost:#{port}/postgres") do
      assert_match "Database migration complete", shell_output("#{bin}/lakekeeper migrate")
    ensure
      system pg_ctl, "stop"
    end
  end
end
