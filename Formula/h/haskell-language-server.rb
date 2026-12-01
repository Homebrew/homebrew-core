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
    manifest_sha256 "47a33c5f4d9ebbf32e9403530fb4cd26dc4e2bc93a48e483a3df4d9330bb2467"
    sha256 cellar: :any, arm64_golden_gate: "b2f930507dbcc3a08ebd191f87f9a97de420f825d3a04943c0990613c7e611d8"
    sha256 cellar: :any, arm64_tahoe:       "8c8671fe33d587a20c4dddd32dae6a6a0cdaf13d757ebab21b7ae92582ba245b"
    sha256 cellar: :any, arm64_sequoia:     "30a00922790467a9cfc3c1a2688b6c8836b55e0c0cd3587a8b6982c77b0a0ee5"
    sha256 cellar: :any, arm64_linux:       "1b8ece4c3573e4a49873648bc6bc6bde06829d8d2b82315a28367492f7d017d5"
    sha256 cellar: :any, x86_64_linux:      "20b0adf968d7dea0a6276b821643200c872a0b57f02dea96406f99337e45d6f8"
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
