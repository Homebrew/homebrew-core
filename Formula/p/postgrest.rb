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
    manifest_sha256 "c2f633f8e32f6077610ad8ac74c6827a39c4ac97cb3b412b0038569cfe02d7df"
    sha256 cellar: :any, arm64_golden_gate: "1b0114134ea2cd0093d2492c551ca1d6141fa542b25d76a1d169d0e0cbe9174a"
    sha256 cellar: :any, arm64_tahoe:       "f1e062418188c409308eef56d153a8f697837fc90d68cb45c64e7610be5d7aaf"
    sha256 cellar: :any, arm64_sequoia:     "7a3f5281eb72e189b62c2e275fca06cdfab88567c7d898594d989d657a80aa7d"
    sha256 cellar: :any, arm64_linux:       "8e5b9c7375dbdb75b49cec4244e71431bae0e13044c18389180a4d177a9aa34b"
    sha256 cellar: :any, x86_64_linux:      "980cd9fe483f7b404854ebec154f01282067758038913a1df6c98f037fc1338f"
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
