class HopenpgpTools < Formula
  desc "Command-line tools for OpenPGP-related operations"
  homepage "https://hackage.haskell.org/package/hopenpgp-tools"
  url "https://hackage.haskell.org/package/hopenpgp-tools-0.26.4/hopenpgp-tools-0.26.4.tar.gz"
  sha256 "01d58a2b261fdb8958502b31a2815bd47e4d58e8ce33c3fcfec801886f3cbbf6"
  license "AGPL-3.0-or-later"
  head "https://salsa.debian.org/clint/hOpenPGP.git", branch: "main"

  bottle do
    manifest_sha256 "41740dacf4b590cb6de96ad653cafde9fc4547bf41da36951c654f552bbe12d4"
    sha256 cellar: :any, arm64_golden_gate: "9c7e181eedae4818edaca53938e47437af504f1948ba79b6d8d776e16b5aa9cd"
    sha256 cellar: :any, arm64_tahoe:       "3f03418b393481fd10d93de53e62e7e8bb65f4bc31648c8294d0dd24226cdcf4"
    sha256 cellar: :any, arm64_sequoia:     "4969d7b34653653ff6dca7504b7f6e8b7007c1585ebed01b8831c5e423afcf0a"
    sha256 cellar: :any, arm64_linux:       "91fb9592187d88fe19d99cd3fcc0c4dbf9daa7b6efc57fbb3b27cca4baa0487a"
    sha256 cellar: :any, x86_64_linux:      "a1190559dc7d7b9807c28b813adf0b7fc30a27b696620369653ac19478676d4b"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "pkgconf" => :build
  depends_on "gmp"
  depends_on "libyaml"
  depends_on "nettle"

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
    testing_key = shell_output("#{bin}/hop generate-key --profile=rfc4880 'Testing <testing@foo.bar>'")
    testing_cert = pipe_output("#{bin}/hop extract-cert", testing_key, 0)
    (testpath/"testing.key").write testing_key
    (testpath/"testing.cert").write testing_cert
    (testpath/"test.txt.asc").write pipe_output("#{bin}/hop sign --as=text testing.key", message, 0)
    pipe_output("#{bin}/hop verify test.txt.asc testing.cert", message, 0)
    output = pipe_output("#{bin}/hokey lint", pipe_output("#{bin}/hop dearmor", testing_cert, 0), 0)
    assert_match "Testing <testing@foo.bar>", output
  end
end
