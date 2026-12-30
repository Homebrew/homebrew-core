class HaskellLanguageServer < Formula
  desc "Integration point for ghcide and haskell-ide-engine. One IDE to rule them all"
  homepage "https://github.com/haskell/haskell-language-server"
  url "https://github.com/haskell/haskell-language-server/releases/download/2.15.0.0/haskell-language-server-2.15.0.0-src.tar.gz"
  sha256 "a6ecf9eeac802dfa358f151d4309803ca082671ed18195d1db0d60771a2159e2"
  license "Apache-2.0"
  revision 3
  head "https://github.com/haskell/haskell-language-server.git", branch: "master"

  # we need :github_latest here because otherwise
  # livecheck picks up spurious non-release tags
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "556b3b218523dd5a9cdb67c34e961ddbb7de6163f38e71944a20b7c171e2beae"
    sha256 cellar: :any, arm64_golden_gate: "25435e9388c55825880615db701337ef67f54f587158cfdd175fd0e1e68346da"
    sha256 cellar: :any, arm64_tahoe:       "6af5aa3d9d12ef8b72e3cf26efcc18c937b826d1a96c2fcb41144054bafccb0d"
    sha256 cellar: :any, arm64_sequoia:     "1e78fc421a0ea49af25ed9f8eac5f13e000d877882524f03e35ee802d54d8a0d"
    sha256 cellar: :any, arm64_linux:       "02508bfbf12201398fef4f71a8690bdeb72028e57a175a838da13981c4d098f2"
    sha256 cellar: :any, x86_64_linux:      "e6feabfeb01933fdee95a9466948bebf98d328d60c8cc98b88a48e7b6dfea9a3"
  end

  depends_on "cabal-install" => [:build, :test]
  depends_on "ghc" => [:build, :test]
  depends_on "ghc@9.12" => [:build, :test]
  depends_on "gmp"
  depends_on "libyaml"

  uses_from_macos "libffi"
  uses_from_macos "ncurses"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Backport support for GHC 9.14.2, remove in the next release
  patch do
    file "Patches/haskell-language-server/ghc-9.14.2.patch"
    type :backport
    resolves "https://github.com/haskell/haskell-language-server/pull/5045"
  end

  deny_network_access!

  def ghcs
    deps("ghc").map(&:to_formula).sort_by(&:version)
  end

  def fetch
    # Cannot dynamically link when supporting multiple versions of GHC in single formula
    args = [
      "--constraint=libyaml +system-libyaml",
      "--disable-executable-dynamic",
      "--flags=-dynamic -test-exe",
    ]
    # Work around failure: ld: B/BL out of range 204883708 (max +/-128MB)
    args << "--ghc-option=-optl-ld_classic" if DevelopmentTools.clang_build_version == 1500 && Hardware::CPU.arm?

    system "cabal", "v2-configure", *args
    system "cabal", "v2-update"
    ghcs.each do |ghc|
      system "cabal", "v2-install", "--only-download", "--with-compiler=#{ghc.bin}/ghc", *std_cabal_v2_args
    end
  end

  def install
    ghcs.each do |ghc|
      system "cabal", "v2-install", "--with-compiler=#{ghc.bin}/ghc", *std_cabal_v2_args

      cmds = ["haskell-language-server", "ghcide-bench"]
      cmds.each do |cmd|
        bin.install bin/cmd => "#{cmd}-#{ghc.version}"
        bin.install_symlink "#{cmd}-#{ghc.version}" => "#{cmd}-#{ghc.version.major_minor}"
      end
      (bin/"haskell-language-server-wrapper").unlink if ghc != ghcs.last
    end
  end

  def caveats
    ghc_versions = ghcs.map { |ghc| ghc.version.to_s }.join(", ")

    <<~EOS
      #{name} is built for GHC versions #{ghc_versions}.
      You need to provide your own GHC or install one with
        brew install #{ghcs.last}
    EOS
  end

  test do
    (testpath/"valid.hs").write <<~HASKELL
      f :: Int -> Int
      f x = x + 1
    HASKELL

    (testpath/"invalid.hs").write <<~HASKELL
      f :: Int -> Int
    HASKELL

    ghcs.each do |ghc|
      with_env(PATH: "#{ghc.bin}:#{ENV["PATH"]}") do
        hls = bin/"haskell-language-server-#{ghc.version.major_minor}"
        assert_match "Completed (1 file worked, 1 file failed)", shell_output("#{hls} #{testpath}/*.hs 2>&1", 1)
      end
    end
  end
end
