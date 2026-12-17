class HaskellLanguageServer < Formula
  desc "Integration point for ghcide and haskell-ide-engine. One IDE to rule them all"
  homepage "https://github.com/haskell/haskell-language-server"
  url "https://github.com/haskell/haskell-language-server/releases/download/2.15.0.0/haskell-language-server-2.15.0.0-src.tar.gz"
  sha256 "a6ecf9eeac802dfa358f151d4309803ca082671ed18195d1db0d60771a2159e2"
  license "Apache-2.0"
  revision 1
  head "https://github.com/haskell/haskell-language-server.git", branch: "master"

  # we need :github_latest here because otherwise
  # livecheck picks up spurious non-release tags
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    rebuild 1
    manifest_sha256 "0a6cabee6e465a66f4fcb63c87acae8c2a904ff4c66299aa848bd9a202b250a9"
    sha256 cellar: :any, arm64_golden_gate: "b5b6fa989291c838e53f0a713768d21d004662ac35321bc914daeea929d19732"
    sha256 cellar: :any, arm64_tahoe:       "9bef49d4d54ec5eab2a34d1c24df8b631db0975ecef8571bc3d5a3524227f7e3"
    sha256 cellar: :any, arm64_sequoia:     "80ae0611b5cfa0ef547f2b8e1f3801cc7454da894abd296bd914c7466c5f3b7f"
    sha256 cellar: :any, arm64_linux:       "1df3395b34aaf6895a5b0a3700148f030a9e142026279634f37f7db2a7fcd39a"
    sha256 cellar: :any, x86_64_linux:      "326f789ef1b852dc2f658433d7a8be642feba57641d900dd67203c42ed0862dc"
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
