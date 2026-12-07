class Ghcup < Formula
  desc "Installer for the general purpose language Haskell"
  homepage "https://www.haskell.org/ghcup/"
  url "https://hackage.haskell.org/package/ghcup-0.2.7.1/ghcup-0.2.7.1.tar.gz"
  sha256 "6938329d3a268876accc645da5d6924748c6f438df3c817eef6fe09ea500fcfe"
  license "LGPL-3.0-only"
  head "https://codeberg.org/haskell/ghcup-hs.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "7c3aa4bc5292a6d405368e39a9b883b039d5ac0d26f508cbd673fb0846b5b7e4"
    sha256 cellar: :any, arm64_golden_gate: "2cb2653fed0088758c6e56acab37b6eef661609e1dde1f6af2d787a9f421a6ac"
    sha256 cellar: :any, arm64_tahoe:       "41ac1d7c50f5cc48c7f797cfa10ac7c3ba815b86ade6fb317f2bea1f1e00ce6d"
    sha256 cellar: :any, arm64_sequoia:     "98ad00690c1f8d6ea6e7e8f859fb4f6d997b25eed1391f18d74a6ac36f456311"
    sha256 cellar: :any, arm64_sonoma:      "5bb1fe22532e7731ab40a00e98a5558df4f96ede37e6f6a7d26db8a0383fafd8"
    sha256 cellar: :any, sonoma:            "cdf9bbd2fc71898a50b17e1e92bcc83eda6ecdfb1958da55a0895140afbfb038"
    sha256 cellar: :any, arm64_linux:       "089fec38ff35dfc54fac87c44bfc3f1b4a863bca6dd1245ad67a8a0b567ac637"
    sha256 cellar: :any, x86_64_linux:      "df6f982eac74479a58ec6a3ed66b6d01232692b99655688b60d4f20df4854223"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "pkgconf" => :build
  depends_on "gmp"
  depends_on "libarchive"
  depends_on "libyaml"
  depends_on "xz"

  uses_from_macos "libffi"
  uses_from_macos "ncurses"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def fetch
    # Avoid developer flags. cabal.project.release is for release build but bundles libs
    rm "cabal.project" if build.head?

    # Allow newer is a workaround for GHC 9.14 until serialise > 0.2.6.1 and dhall > 1.42.3.
    # Enable yaml-streamly to match upstream binary but disable bundled library fallbacks.
    system "cabal", "v2-configure", "--allow-newer=base,template-haskell",
                                    "--constraint=libarchive +system-libarchive",
                                    "--constraint=libyaml-streamly +system-libyaml",
                                    "--constraint=xz +system-xz",
                                    "--flags=+yaml-streamly"

    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args

    bash_completion.install "scripts/shell-completions/bash" => "ghcup"
    fish_completion.install "scripts/shell-completions/fish" => "ghcup.fish"
    zsh_completion.install "scripts/shell-completions/zsh" => "_ghcup"
  end

  test do
    assert_match "ghc", shell_output("#{bin}/ghcup list")
    assert_match version.to_s, shell_output("#{bin}/ghcup --version")
  end
end
