class Ghcup < Formula
  desc "Installer for the general purpose language Haskell"
  homepage "https://www.haskell.org/ghcup/"
  url "https://hackage.haskell.org/package/ghcup-0.2.7.1/ghcup-0.2.7.1.tar.gz"
  sha256 "6938329d3a268876accc645da5d6924748c6f438df3c817eef6fe09ea500fcfe"
  license "LGPL-3.0-only"
  head "https://codeberg.org/haskell/ghcup-hs.git", branch: "master"

  bottle do
    manifest_sha256 "5d6e055a4fdbfba8d57e95247e5a120c7b5fbb30e1b08ebee6e91db95beee0f5"
    sha256 cellar: :any, arm64_golden_gate: "67424c8e979eaf06d063a085f3cdf55e22217cd83f988a63ed25b75a9f46e1f6"
    sha256 cellar: :any, arm64_tahoe:       "61390835a0424524308f22ad04c30cfdcff388e638ca85973133e3868036881b"
    sha256 cellar: :any, arm64_sequoia:     "97fb8549c43dc3d674f6c360422dc225ec9cb652adc15393b08db0b536533f24"
    sha256 cellar: :any, arm64_linux:       "4c98179b42cd3cd0e42936c5eecffb2ef18f7e5aeadc844d6537a62413ca6d54"
    sha256 cellar: :any, x86_64_linux:      "31246990458ae7b29be2b4861ffb0fc6c60006148cbd10c8bf5ff189d9633c83"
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
