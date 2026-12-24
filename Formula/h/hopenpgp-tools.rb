class HopenpgpTools < Formula
  desc "Command-line tools for OpenPGP-related operations"
  homepage "https://hackage.haskell.org/package/hopenpgp-tools"
  url "https://hackage.haskell.org/package/hopenpgp-tools-0.27.0/hopenpgp-tools-0.27.0.tar.gz"
  sha256 "35fea1d6f53f5d01efaf6884b6abae829b92c43055cc54e6e194ec55fbba920a"
  license "AGPL-3.0-or-later"
  head "https://salsa.debian.org/clint/hOpenPGP.git", branch: "main"

  bottle do
    manifest_sha256 "6704f5a6af198a58839b8bfebd55001b49422c8e22c3589dcace5c54aebe4005"
    sha256 cellar: :any, arm64_golden_gate: "9e8f63f21446b67037e34d58c3687c38e3a24ca62613a9d8eee931836d7035b4"
    sha256 cellar: :any, arm64_tahoe:       "908748e46cfd10101d7029b571ceed91317016718ccb67e206061a8af7f1bad8"
    sha256 cellar: :any, arm64_sequoia:     "742050d49a7fb040ce3ef2c66714b97f767747f20385b90434c00baf4daa1f63"
    sha256 cellar: :any, arm64_linux:       "bf71e2eb5e775887b3bf4877be9fae8c1364e25d941d66bb3d3b0b80b751bde7"
    sha256 cellar: :any, x86_64_linux:      "4e938ca1f3bbf7437d8d64e796e2dfd1785c81e8d19b12b6cf5362e23cb68c6b"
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
