class Darcs < Formula
  desc "Distributed version control system that tracks changes, via Haskell"
  homepage "https://darcs.net/"
  url "https://hackage.haskell.org/package/darcs-2.18.6/darcs-2.18.6.tar.gz"
  sha256 "138948b8ab4f2823fcf82695e06bdea90bdd15d47a2f225ac76f378c217b31b7"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "7ecca4dba7688c5ee952de05325daed49e28af5eed6a6144fcea68a07f36b24f"
    sha256 cellar: :any, arm64_golden_gate: "ee649a41090af9718ffaa533332fc2afe5bd51d0dbace8f112168ffddaf64757"
    sha256 cellar: :any, arm64_tahoe:       "94bd12bae37891dd07f7ada31cf7f9165bd170aef6d7a1a90b0ab4e4dac9159f"
    sha256 cellar: :any, arm64_sequoia:     "d242047a60fba731639dd9404c9f5b03a50d4a5a3f23cf5bcdc307d0ff908dc0"
    sha256 cellar: :any, arm64_linux:       "16033e80b46705ca3978ce831f75913df6b8fb12de64fe60af3724d9e684b3e2"
    sha256 cellar: :any, x86_64_linux:      "151eeab5b5e0a95ce6704e6f7cac3aadb667b9ac22d3f61e8088be204cf96873"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "gmp"

  uses_from_macos "libffi"
  uses_from_macos "ncurses"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    # Workaround to build serialise with GHC 9.14, https://github.com/well-typed/cborg/issues/386
    # Also help resolver pick newer aeson for MonadFail fixes
    system "cabal", "v2-configure", "--allow-newer=base", "--constraint=aeson>=1.4.4.0"

    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args
  end

  test do
    mkdir "my_repo" do
      system bin/"darcs", "init"
      Pathname("foo").write "hello homebrew!"
      system bin/"darcs", "add", "foo"
      system bin/"darcs", "record", "-am", "add foo", "--author=homebrew"
    end
    system bin/"darcs", "get", "my_repo", "my_repo_clone"
    assert_equal "hello homebrew!", (testpath/"my_repo_clone/foo").read
  end
end
