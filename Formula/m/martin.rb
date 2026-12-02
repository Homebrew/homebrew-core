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
    manifest_sha256 "39c8290472ca6826104009ba955ade6cc079b161858003a21b40aa0a82e23ad6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1799b5a32a4bc064cf36ad982d1804d02cc17db89773a07b706aee6b458c5283"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9ce143aad121e6e79eb7906512da140b2f530951895b3a0fe54b489a3158483e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d24d27284df5223493c6e7c51b99a96ccb5c1617034abc0657f8c3df97a1dff2"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "7b94e1c951b46134b39189689909fe704f4c32a516b91a57c08982381ac2b405"
    sha256 cellar: :any,                 arm64_linux:       "04c51c13e635dd83fb44a5c2dfb2bfb2637127240d63633c737e439c461d26f5"
    sha256 cellar: :any,                 x86_64_linux:      "513211b43540ad756186a9dfa168b3a0b3a40bb19cf36079e3fe7616dde242e3"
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
