class HopenpgpTools < Formula
  desc "Command-line tools for OpenPGP-related operations"
  homepage "https://hackage.haskell.org/package/hopenpgp-tools"
  url "https://hackage.haskell.org/package/hopenpgp-tools-0.27.6/hopenpgp-tools-0.27.6.tar.gz"
  sha256 "b7e461d87725375ccc8c37b67f50fe8894b9002a0bfd7e4e01a4d1ceeb16a6d1"
  license "AGPL-3.0-or-later"
  head "https://salsa.debian.org/clint/hOpenPGP.git", branch: "main"

  bottle do
    manifest_sha256 "0aa8dae0b9d71806b6835de6afd08f8ad186eab27cb5aed7f7e6fe9d7d567fa0"
    sha256 cellar: :any, arm64_golden_gate: "4379019a649b992414da20d3f325d30fa4512b11a9e5bccdd8ab0736219cf156"
    sha256 cellar: :any, arm64_tahoe:       "a2ee19889e6b6aca5a3615493e4c779cbf2258af0bfcc3b61f06f76396e45aec"
    sha256 cellar: :any, arm64_sequoia:     "330a50e94bfaab2c4ec42c8df65aaf76417a6f5f6f5f172f60c82cb87c6508ca"
    sha256 cellar: :any, arm64_linux:       "9e33cf59ad1deaf1d09eea7ffec8113796584d6b5bcbf6a2adad166656a1da5d"
    sha256 cellar: :any, x86_64_linux:      "931ce7c819c8a181899f24bfb2bdd40692651ff115b6018fa9d65b9245c60133"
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
