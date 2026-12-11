class Inko < Formula
  desc "Safe and concurrent object-oriented programming language"
  homepage "https://inko-lang.org/"
  url "https://releases.inko-lang.org/0.22.0.tar.gz"
  sha256 "4245a2cbd4984ca330195c1c67164d250f2902d8859ee042b3770e02def0d168"
  license "MPL-2.0"
  head "https://codeberg.org/inko-lang/inko.git", branch: "main"

  # The upstream website doesn't provide easily accessible version information
  # or link to release tarballs, so we check the release manifest file that
  # the Inko version manager (`ivm`) uses.
  livecheck do
    url "https://releases.inko-lang.org/manifest.txt"
    regex(/^v?(\d+(?:\.\d+)+)$/im)
  end

  bottle do
    manifest_sha256 "a7373ba01b82e6b39c27d7b0b604c7c4ac2a0c6e2a1356ff4a3dfad308f0e8f8"
    sha256 cellar: :any, arm64_golden_gate: "f5a770f83a496f091b0560cb07b3e4c2661909c419144336ffca927d00721875"
    sha256 cellar: :any, arm64_tahoe:       "ed8ef5bfefdeeef1a5de27f178ea631dc7bac083c2f9ab80ce6000bcd159849b"
    sha256 cellar: :any, arm64_sequoia:     "55bb051f270e91b5212ec626b171c383d1b5f814d7cf192518bc583f9167a479"
    sha256 cellar: :any, arm64_linux:       "eae189cb1e3ad0fe47c49ed7956933fec8eb2b08af300e12e31598a49df78962"
    sha256 cellar: :any, x86_64_linux:      "135eaec17b930a54c152bf19a0e44fd96aeee492dc1ba882648ce69aa5e27dca"
  end

  depends_on "rust" => :build
  depends_on "llvm"

  uses_from_macos "libffi"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Avoid statically linking to LLVM
    inreplace "compiler/Cargo.toml", 'prefer-static"]', 'force-dynamic"]'

    system "make", "build", "PREFIX=#{prefix}"
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    (testpath/"hello.inko").write <<~INKO
      import std.stdio (Stdout)

      type async Main {
        fn async main {
          Stdout.new.print('Hello, world!')
        }
      }
    INKO
    assert_equal "Hello, world!\n", shell_output("#{bin}/inko run hello.inko")
  end
end
