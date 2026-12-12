class Lakekeeper < Formula
  desc "Apache Iceberg REST Catalog"
  homepage "https://docs.lakekeeper.io"
  url "https://github.com/lakekeeper/lakekeeper/archive/refs/tags/v0.15.3.tar.gz"
  sha256 "57c97268ee65e7ff88ac0f98ddd536c10c221e67f89d880c3d12b6bb1939c455"
  license "Apache-2.0"
  head "https://github.com/lakekeeper/lakekeeper.git", branch: "main"

  bottle do
    manifest_sha256 "d8ec2de872fd4f02bd1f1c101e9d1f8b04bd414c9b5b629107dd026f70ebacf1"
    sha256 cellar: :any, arm64_golden_gate: "cf898c81d6b49daa2bb204e91e9a07176f9acec06004fe89c3833ca63a422457"
    sha256 cellar: :any, arm64_tahoe:       "67f9fd66b1db14d143faac6418b5939e628291e4b1dbe1eb3b1b6431c753d0f8"
    sha256 cellar: :any, arm64_sequoia:     "155a3746ac48209d3a94816696bc97130f8dbb82ef4cb4393065432615badf0a"
    sha256 cellar: :any, arm64_linux:       "cf2c48ca9d4ea97de821fb12562c6f8e8a83b1cbe1bd8776e8605f156ec52dcb"
    sha256 cellar: :any, x86_64_linux:      "6cefcfaaba848006237782e17c5caf0761d5431722f754551fe9e82b22e6fb07"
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
