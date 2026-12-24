class HopenpgpTools < Formula
  desc "Command-line tools for OpenPGP-related operations"
  homepage "https://hackage.haskell.org/package/hopenpgp-tools"
  url "https://hackage.haskell.org/package/hopenpgp-tools-0.27.0/hopenpgp-tools-0.27.0.tar.gz"
  sha256 "35fea1d6f53f5d01efaf6884b6abae829b92c43055cc54e6e194ec55fbba920a"
  license "AGPL-3.0-or-later"
  head "https://salsa.debian.org/clint/hOpenPGP.git", branch: "main"

  bottle do
    manifest_sha256 "16ec1174c826475f7eadeacd32fbbbe1775dc082e24b0f3917a6aa1a0c600d97"
    sha256 cellar: :any, arm64_golden_gate: "407ac1aebe28a17f1667a5d0a52a42558096a6a7f8770d9a54655859a57bf2f1"
    sha256 cellar: :any, arm64_tahoe:       "cf78d69919ff3e87caadd8a246462dea1b16e984a8b464e2a928e20f1967a7a1"
    sha256 cellar: :any, arm64_sequoia:     "0fff3fe97d547fa211751fe0836e5ca1dbb0d9255233c6f94c881cb0cc58db2b"
    sha256 cellar: :any, arm64_linux:       "9d34221e5e56ae5d42dde3b294a69854ab0f289b51e6d88bf6b03b4caf49207a"
    sha256 cellar: :any, x86_64_linux:      "4b22c7c4b0ab0d323a1326180accce25a7e6abfb263475477d966fad12a2138d"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "pkgconf" => :build
  depends_on "gmp"
  depends_on "libyaml"
  depends_on "nettle"

  uses_from_macos "bzip2"
  uses_from_macos "libffi"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # TODO: remove resource after once haskell-nettle supports Nettle 4
  # https://github.com/stbuehler/haskell-nettle/issues/12
  resource "nettle" do
    url "https://hackage.haskell.org/package/nettle-0.3.1.1/nettle-0.3.1.1.tar.gz"
    sha256 "d548552c257ad0c64ddec7d4605456b0d0a672ca95eb6a3f761e19c6815acb42"

    # Apply Arch Linux patch until upstream supports Nettle 4
    patch do
      url "https://gitlab.archlinux.org/archlinux/packaging/packages/haskell-nettle/-/raw/aeed8e35267fb46cb17b137ecb12d2d34caefdb2/nettle-4.patch"
      sha256 "7de52534a84bff5f6893ac9267d268990ab2532d73016fa8dc31ef9169cc2c08"
      type :unofficial
    end
  end

  deny_network_access!

  def fetch
    # Workaround to use newer GHC
    rm "cabal.project" if build.head?
    (buildpath/"cabal.project").write "packages: . vendor/*/*.cabal"
    (buildpath/"vendor/nettle").install resource("nettle")

    # Allow-newer is a workaround for GHC 9.14, https://github.com/fumieval/data-functor-logistic/pull/5
    system "cabal", "v2-configure", "--allow-newer=base,transformers-compat",
                                    "--constraint=libyaml +system-libyaml"
    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args
  end

  test do
    message = "Hello world"
    testing_key = shell_output("#{bin}/hop generate-key --profile=experimental-p521 'Testing <testing@foo.bar>'")
    testing_cert = pipe_output("#{bin}/hop extract-cert", testing_key, 0)
    (testpath/"testing.key").write testing_key
    (testpath/"testing.cert").write testing_cert
    (testpath/"test.txt.asc").write pipe_output("#{bin}/hop sign --as=text testing.key", message, 0)
    pipe_output("#{bin}/hop verify test.txt.asc testing.cert", message, 0)
    output = pipe_output("#{bin}/hokey lint", pipe_output("#{bin}/hop dearmor", testing_cert, 0), 0)
    assert_match "Testing <testing@foo.bar>", output
  end
end
