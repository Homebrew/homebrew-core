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
    manifest_sha256 "68b69bc4fb140da48bf6f92c0daee9b836738e844b91e8d31243e20920002be3"
    sha256 cellar: :any, arm64_golden_gate: "f634fe3302226778a81a93978a05c11f7db13013bd309b0f211c326bd0e8e1f5"
    sha256 cellar: :any, arm64_tahoe:       "53f6f194fa805b44555b79c157f4fd2d9b6873589d512a1fc95368f9b2cd80cf"
    sha256 cellar: :any, arm64_sequoia:     "07cfa78e58272b07664bb6997c2eba05a14ccb0dd993b488df45ea18835401d2"
    sha256 cellar: :any, arm64_linux:       "e5a160d05aa710fdf9674f66ff79f68a1339246c7e717cf66af821ce027f7de2"
    sha256 cellar: :any, x86_64_linux:      "75709d9573919735f14b35583ef3b9f0f5796c245ba2f06fc5cdfded8307f9df"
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
