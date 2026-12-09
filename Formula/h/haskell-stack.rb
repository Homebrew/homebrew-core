class HaskellStack < Formula
  desc "Cross-platform program for developing Haskell projects"
  homepage "https://haskellstack.org/"
  url "https://github.com/commercialhaskell/stack/archive/refs/tags/v3.11.1.tar.gz"
  sha256 "388916c20e2a9e9d343ef40c0c31fbb664cdbf302122ded8508ded8f765cbb4f"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://github.com/commercialhaskell/stack.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    rebuild 2
    manifest_sha256 "c0b05a131df9e9fccdb80152517e34882d5b6c0923ca22f5d95d0788a4eb5895"
    sha256 cellar: :any, arm64_golden_gate: "41aee19bf882d7e56b7009c7397014ffd6e6a8af677f37a504d9f4f317b5359c"
    sha256 cellar: :any, arm64_tahoe:       "33b0e3f03bfcebfc2c2b68f22d6670dbc370ad315872185995cdd6e1eb958d1e"
    sha256 cellar: :any, arm64_sequoia:     "47648bed8a3ee354cc0ecac61af9c116ccc7e97f15c922e0a3c9a843b0922460"
    sha256 cellar: :any, arm64_linux:       "68930400fed5bb47882ab0393ced82d90ff60caf0cd812178745bd14ab0d22b4"
    sha256 cellar: :any, x86_64_linux:      "572ab5da58e5ece5bb6f127b48293b61a9f67dcdf88d2e2cdc10b90b847a2cdd"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "gmp"
  depends_on "libyaml"

  uses_from_macos "libffi"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def fetch
    # Remove locked dependencies which only work with a single patch version of GHC.
    # If there are issues resolving dependencies, then can consider bootstrapping with stack instead.
    (buildpath/"cabal.project").unlink
    (buildpath/"cabal.project").write <<~CABAL
      packages: .
    CABAL

    # Allow-newer is a workaround to build persistent with GHC 9.14
    # Ref: https://github.com/yesodweb/persistent/issues/1619
    system "cabal", "v2-configure", "--allow-newer=template-haskell",
                                    "--constraint=libyaml +system-libyaml"

    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args

    [:bash, :fish, :zsh].each do |shell|
      generate_completions_from_executable(bin/"stack", "--#{shell}-completion-script", bin/"stack",
                                           shells: [shell], shell_parameter_format: :none)
    end
  end

  test do
    system bin/"stack", "new", "test"
    assert_path_exists testpath/"test"
    assert_match "# test", (testpath/"test/README.md").read
  end
end
