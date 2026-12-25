class Postgrest < Formula
  desc "Serves a fully RESTful API from any existing PostgreSQL database"
  homepage "https://github.com/PostgREST/postgrest"
  url "https://github.com/PostgREST/postgrest/archive/refs/tags/v18.0.tar.gz"
  sha256 "354b4a24a0a0a468a26fed588a91d5ff468941375c3e83e295fb74f7b94d8c85"
  license "MIT"
  head "https://github.com/PostgREST/postgrest.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    rebuild 1
    manifest_sha256 "5837a879fc96248ec1a59b52307014b12c93340f55bdeff34a33311221c017e5"
    sha256 cellar: :any, arm64_golden_gate: "714e37c6a37c3ec9c8d95789b8d4f58a40511e8e285411116d344107759e06e7"
    sha256 cellar: :any, arm64_tahoe:       "3ccf118fd4ebbf70b8df6248faf8e86e9ec0ee5e291f2502fb4f3f8c6c992eba"
    sha256 cellar: :any, arm64_sequoia:     "0565364c410fc16f4f454230a7c892ba0fb169fbd2219b4650b435382d097d2e"
    sha256 cellar: :any, arm64_linux:       "b11eb0843f505a6105040976201df795fb9b45c921a2be87215040a83eb0c2df"
    sha256 cellar: :any, x86_64_linux:      "0e17c2e06acb43ef31fe8a38409b590f4bfb0a5f94790af1ea73209eec21094f"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "pkgconf" => :build
  depends_on "botan"
  depends_on "gmp"
  depends_on "libpq"

  uses_from_macos "libffi"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args
  end

  test do
    output = shell_output("#{bin}/postgrest --dump-config 2>&1")
    assert_match "db-anon-role", output
    assert_match "Failed to query database settings for the config parameters", output

    assert_match version.to_s, shell_output("#{bin}/postgrest --version")
  end
end
