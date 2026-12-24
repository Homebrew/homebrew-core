class Hledger < Formula
  desc "Easy plain text accounting with command-line, terminal and web UIs"
  homepage "https://hledger.org/"
  url "https://github.com/simonmichael/hledger/archive/refs/tags/2.0.1.tar.gz"
  sha256 "e13ead02e23980405a097f67534353a4b04d1ecf9ba3b0a0d1c2bb328b1eed70"
  license "GPL-3.0-or-later"
  head "https://github.com/simonmichael/hledger.git", branch: "main"

  # A new version is sometimes present on Hackage before it's officially
  # released on the upstream homepage, so we check the first-party download
  # page instead.
  livecheck do
    url "https://hledger.org/install.html"
    regex(%r{href=.*?/tag/(?:hledger[._-])?v?(\d+\.(?:\d|[1-8]\d+)(?:\.\d+)*)(?:#[^"' >]+?)?["' >]}i)
  end

  bottle do
    manifest_sha256 "bca904d16b06ecf6e045236a80bad86c342898d156fc6c24ad316a94aaa6ffc9"
    sha256 cellar: :any, arm64_golden_gate: "20364670a7a7ba02abc712c0fec62d69169993a75a2d238d69da7aab2a5e39af"
    sha256 cellar: :any, arm64_tahoe:       "6e19afd53e792eed4d94f5eb8f6da6b5127fa58092718a3fb0327a9790562da1"
    sha256 cellar: :any, arm64_sequoia:     "fd0d69f5bfb8571ad1e6580786e37d21be97ab5ca6c668bdef3dc73c5848ecf8"
    sha256 cellar: :any, arm64_linux:       "447302324b9657b0f3660c9c7cc1a525912ed2de55e819649e97a8c45c851ebe"
    sha256 cellar: :any, x86_64_linux:      "bc96405a30f6c26c39910c5ab1b2ec46eeb4125573310d3e50413333c5cca753"
  end

  depends_on "ghc" => :build
  depends_on "haskell-stack" => :build
  depends_on "pkgconf" => :build
  depends_on "gmp"
  depends_on "libyaml"

  uses_from_macos "libffi"
  uses_from_macos "ncurses"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Trying to fetch packages with `stack build --dry-run --prefetch` fails
  # Issue ref: https://github.com/commercialhaskell/stack/issues/5435
  allow_network_access! :build

  def install
    args = %W[
      --flag=libyaml:system-libyaml
      --jobs=#{ENV.make_jobs}
      --local-bin-path=#{bin}
      --no-install-ghc
      --skip-ghc-check
      --system-ghc
    ]
    if OS.linux?
      args << "--ghc-options=-pie"

      # Using global configuration to apply options to all dependencies.
      # -split-sections helps reduce installation size by over 50%.
      Pathname("#{Dir.home}/.stack/config.yaml").write <<~YAML
        ghc-options:
          "$everything": -split-sections -fPIC -fexternal-dynamic-refs
      YAML
    end

    # Let `stack` handle its own parallelization
    ENV.deparallelize { system "stack", "install", *args }

    # Strip binaries to reduce size by ~100MB (~25%) on macOS. This has no impact on Linux. Also done upstream:
    # https://github.com/simonmichael/hledger/blob/hledger-1.52.1/.github/workflows/binaries-mac-arm64.yml#L156-L158
    system "strip", *bin.children if OS.mac?

    man1.install Utils::Gzip.compress(*Dir["hledger*/*.1"])
    info.install Utils::Gzip.compress(*Dir["hledger*/*.info"])
    bash_completion.install "hledger/shell-completion/hledger-completion.bash" => "hledger"
  end

  test do
    system bin/"hledger", "--test"
    system bin/"hledger-ui", "--version"
    system bin/"hledger-web", "--test"
  end
end
