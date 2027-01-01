class Hledger < Formula
  desc "Easy plain text accounting with command-line, terminal and web UIs"
  homepage "https://hledger.org/"
  url "https://github.com/simonmichael/hledger/archive/refs/tags/2.0.4.tar.gz"
  sha256 "957625f2291a0be736c809837fcd76c1520b0bd722c248a6c3a4a3574e36bcc4"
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
    manifest_sha256 "1781b9ded1d7c2293e900b525da95b95e9b487c8f98cb8c99bd9a096406dcfbc"
    sha256 cellar: :any, arm64_golden_gate: "108cfea479922199b8d4b8c17f57373cbc11412d1e06ada191a4af3e6c3bf9dc"
    sha256 cellar: :any, arm64_tahoe:       "6815e14ddffbbf2ce18733f98a657e28c1f1a7e1d829cf7a8726d86cea620c84"
    sha256 cellar: :any, arm64_sequoia:     "577757209025e0993321fe4977610d600a02e2a7f447e2b6e1e5e35bd88e36a2"
    sha256 cellar: :any, arm64_linux:       "6905009f0b5ef7e8db65006eee725a6b875647468c4a46eec5b2400311f2ba76"
    sha256 cellar: :any, x86_64_linux:      "eec4b47bb75c375a42fd1e2e5c33193a5e149540c097715ca903c3a96e5f5957"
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
