class Martin < Formula
  desc "Blazing fast tile server, tile generation, and mbtiles tooling"
  homepage "https://martin.maplibre.org"
  url "https://github.com/maplibre/martin/archive/refs/tags/martin-v2.0.0.tar.gz"
  sha256 "f1db204f2428bf035368ae5f48635b482b3c809e6c6b522e19e0fa8d9d620845"
  license any_of: ["Apache-2.0", "MIT"]

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    regex(/^martin[._-]v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "74e3bd7e0dd1dc6a7d7ea4827fe6f4b3f3dd7a01c6383a93043a624a5da8fdd4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f67831236f1daa26daed8a2dc4e53d1d105d2c94fd9fc8173b87c77d6c2b3025"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a88150211ef4113aa8ff67657ee8bcfd5f71492bd0fd018a1547fc459ccca598"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "685f87797417e48c3dacb3946c5bf4de2c63d06f80e096d438b5e6e7e65967bb"
    sha256 cellar: :any,                 arm64_linux:       "e3ad891614733d189fa41b63497457f1e634ff80636439495583bba0571a6c6c"
    sha256 cellar: :any,                 x86_64_linux:      "d03798176c08fe61d670a1ddb54f47396646a3ae45a0c831b61c1aa076a2d12e"
  end

  depends_on "node" => :build
  depends_on "rust" => :build

  uses_from_macos "sqlite" => :test

  deny_network_access! :build

  def fetch
    cd "crates/martin-ui" do
      system "npm", "ci", *std_npm_args(prefix: false)
    end
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Embed the web UI instead of the placeholder page
    cd "crates/martin-ui" do
      system "npm", "run", "build"
    end

    system "cargo", "install", *std_cargo_args(path: "crates/martin")
    system "cargo", "install", *std_cargo_args(path: "crates/mbtiles")
    pkgshare.install "tests/fixtures/mbtiles"
  end

  test do
    sqlfile = pkgshare/"mbtiles/world_cities.sql"
    mbtiles = testpath/"world_cities.mbtiles"
    system "sqlite3 #{mbtiles} < #{sqlfile}"

    port = free_port
    with_test_process(bin/"martin", mbtiles, "-l", "127.0.0.1:#{port}") do
      sleep 3
      assert_match "Martin Tileserver Dashboard", shell_output("curl -s 127.0.0.1:#{port}")
      assert_match "world_cities", shell_output("curl -s 127.0.0.1:#{port}/catalog")
    end

    system bin/"mbtiles", "summary", mbtiles
  end
end
