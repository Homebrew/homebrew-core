class Patat < Formula
  desc "Terminal-based presentations using Pandoc"
  homepage "https://github.com/jaspervdj/patat"
  license "GPL-2.0-or-later"
  head "https://github.com/jaspervdj/patat.git", branch: "main"

  stable do
    url "https://hackage.haskell.org/package/patat-0.15.2.0/patat-0.15.2.0.tar.gz"
    sha256 "d1f182ecdf145b8db1aacee1c4d46731d197b192e6ef855c3505067c1cea2b65"

    # Backports relaxed dependency constraints to build with GHC >= 9.12
    patch do
      url "https://github.com/jaspervdj/patat/commit/16d568bc414f4f0ced8b4f897c3584fd82a7797a.patch?full_index=1"
      sha256 "1a0f9aa653b9dd8b47acbdaabee3b50b557b87ca8d2c364a85a8f8b8ec637abc"
      type :backport
    end
  end

  bottle do
    rebuild 4
    manifest_sha256 "ffd7affbf029afbb3613b87e2be9c9f1025815b1a497edfca73a5682e3adbb1d"
    sha256 cellar: :any, arm64_golden_gate: "0e21e288e97e2358636d601234e4c055867d22329ff69093baf24a17fb0bba18"
    sha256 cellar: :any, arm64_tahoe:       "4fd23fd901cada4a5a611017722b264ec3aaad52d9a7fee52a5f9169a845ffef"
    sha256 cellar: :any, arm64_sequoia:     "3a5e539e08244cb453925382268686897d1b1f8d6fa3bf2c5951edd1cf38eea9"
    sha256 cellar: :any, arm64_linux:       "354314595265118589665d89b47da25afc637467f0c52818e9147f63c224fd69"
    sha256 cellar: :any, x86_64_linux:      "4697aa11b3e07f896f3a06b0238fcfeada9820c2564ff44be249a453728373cf"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "pandoc" => :build
  depends_on "pkgconf" => :build
  depends_on "gmp"
  depends_on "libyaml"

  uses_from_macos "libffi"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cabal", "v2-configure", "--constraint=libyaml +system-libyaml"
    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args
  end

  test do
    test_file = testpath/"test.md"
    test_file.write <<~MARKDOWN
      # Hello from Patat
      Slide 1
      ---
      Slide 2
    MARKDOWN
    output = shell_output("#{bin}/patat --dump --force #{test_file}")
    assert_match "Hello from Patat", output

    assert_match version.to_s, shell_output("#{bin}/patat --version")
  end
end
