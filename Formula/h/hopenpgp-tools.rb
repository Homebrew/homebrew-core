class HopenpgpTools < Formula
  desc "Command-line tools for OpenPGP-related operations"
  homepage "https://hackage.haskell.org/package/hopenpgp-tools"
  url "https://hackage.haskell.org/package/hopenpgp-tools-0.27.3/hopenpgp-tools-0.27.3.tar.gz"
  sha256 "9faa33e8522c2349775f4745b1f2e6e4fa9c4e70e7e178f72f63ba03cf455df9"
  license "AGPL-3.0-or-later"
  head "https://salsa.debian.org/clint/hOpenPGP.git", branch: "main"

  bottle do
    manifest_sha256 "e1176f9e5d3d9defb192fafc42788f950e8bf0116f49a4437b3aa1818de8d329"
    sha256 cellar: :any, arm64_golden_gate: "93f6306023d17ee9555ecdec10f709f0bcfa0f984d9e3d3785269a438838bdca"
    sha256 cellar: :any, arm64_tahoe:       "efa62045b83e28ee9f35cb10946c66bc65512aeaa28dd6cf3dc550bfff7fc85e"
    sha256 cellar: :any, arm64_sequoia:     "749faa44b2baea92a6db780d4e29b0adb5b1ddc085e3dc279c129555ffb62fdd"
    sha256 cellar: :any, arm64_linux:       "4df1852b26346e97a0ff1f6083cd88bde31a01e4477bd30cd555a7b6e2302df1"
    sha256 cellar: :any, x86_64_linux:      "d048d4d04f65b060bde23d6763c27eae37bab3dff29f50172a64fd11de5161e9"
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
