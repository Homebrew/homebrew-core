class Hledger < Formula
  desc "Easy plain text accounting with command-line, terminal and web UIs"
  homepage "https://hledger.org/"
  url "https://github.com/simonmichael/hledger/archive/refs/tags/2.0.3.tar.gz"
  sha256 "c41ba45f5094891750988d4d2273202749433599358b7f8597831e68bd08e0f5"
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
    manifest_sha256 "4323ba22f1fb0847d9cc3c221dea314e7e3f1dc8f5991524304447c55c61529e"
    sha256 cellar: :any, arm64_golden_gate: "ba3ad0462e19163264ec1010700780caf37f2a42c4f5d6cbaaed117a7cb11d62"
    sha256 cellar: :any, arm64_tahoe:       "ea47c10d8e238e89447ee0e1341952f8ddfda6247cbe24edfac1064287d440c2"
    sha256 cellar: :any, arm64_sequoia:     "d95c27e6766cb690e29babb8a6b53234adb37029012d416fe1b32adb888d6722"
    sha256 cellar: :any, arm64_linux:       "816820a47a7e55393e502257ed9d4ae95180f69b810b3aaa73c318a405ffb01b"
    sha256 cellar: :any, x86_64_linux:      "943803dda3732012a2e2469bf90b796564370fab61dd30a95175503486cffa98"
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
