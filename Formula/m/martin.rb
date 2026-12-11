class Martin < Formula
  desc "Blazing fast tile server, tile generation, and mbtiles tooling"
  homepage "https://martin.maplibre.org"
  url "https://github.com/maplibre/martin/archive/refs/tags/martin-v2.1.0.tar.gz"
  sha256 "41e42622c690ef411080faeeb5d9e6a3c85dbbfcafa520ad27e6e6b26d7a3724"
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
    manifest_sha256 "d74ff26c2351d8bda447c9d81fdc54228675bbebbbf2fe7117ebd61699e5d5dd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f418c254b1b48deb8afc842a7c502aac0c02d6508a28c18e115ac42fd6375e92"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "492a481913eb42ef8b2c56da4f3e80cd9afb60e31476453eea2d87e010830550"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8f03780b4416a576ed89a43d0140196e52b65d8c61d9387818e88e8c6e7596b9"
    sha256 cellar: :any,                 arm64_linux:       "a87cfb3d40454a57a35e891e3bee5808ddce558d8319cc21e8c21ecaf4a956ee"
    sha256 cellar: :any,                 x86_64_linux:      "589b27bd638c71656c80c1b962d32e26c95f1b5c2fe3e4f46c0494c1255f982d"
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
