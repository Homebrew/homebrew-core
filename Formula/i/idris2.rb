class Idris2 < Formula
  desc "Pure functional programming language with dependent types"
  homepage "https://www.idris-lang.org/"
  url "https://github.com/idris-lang/Idris2/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "7b85226098c5dee96a0a77c892932d2e9fab8e5a5c2d08a0525520e1f4405551"
  license "BSD-3-Clause"
  revision 2
  head "https://github.com/idris-lang/Idris2.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "7e231452428f854c5d228844b110c1685d5fc81ba1e7b04c5455f590ee9aea0b"
    sha256 cellar: :any, arm64_golden_gate: "b3f359aaa7f32ed0f336184c075647140e8d61f2ce2c67deb1b1303f7960172b"
    sha256 cellar: :any, arm64_tahoe:       "bc79c1d3cfd49f78f1a78492808221fb3d7168a98ffd0ca159728af2c7e238d7"
    sha256 cellar: :any, arm64_sequoia:     "ef58d9cc4e369cb6bd3ef8607b22b1c4b5bd4d013f31168e8580db6137cb8d6d"
    sha256 cellar: :any, arm64_linux:       "3412e9a0acf1fdbd77d4b81ec463562cc8052a353660448e287ddc4ee904724f"
    sha256 cellar: :any, x86_64_linux:      "be84165c9a405e75c02d2e273342542f21190e2003ebd812d0e97cc7f4b75dbf"
  end

  depends_on "gmp" => :build
  depends_on "chezscheme"

  deny_network_access!

  def install
    scheme = formula_opt_bin("chezscheme")/"chez"

    ENV.deparallelize
    ENV["CHEZ"] = scheme
    system "make", "bootstrap", "SCHEME=#{scheme}", "PREFIX=#{libexec}"
    system "make", "install", "PREFIX=#{libexec}"
    system "make", "install-with-src-libs", "PREFIX=#{libexec}"
    (bin/"idris2").write_env_script libexec/"bin/idris2", IDRIS2_PREFIX: "${IDRIS2_PREFIX:-#{libexec}}"
    # Keep the build prefix out of the serialised IdrisPaths module.
    system "make", "install-with-src-api", "IDRIS2_PREFIX=", "IDRIS2_BOOT=#{bin}/idris2"
    lib.install_symlink Dir[libexec/"lib"/shared_library("*")]
    generate_completions_from_executable(libexec/"bin/idris2", "--bash-completion-script", "idris2",
                                         shells: [:bash], shell_parameter_format: :none)
  end

  test do
    (testpath/"hello.idr").write <<~IDRIS
      module Main
      main : IO ()
      main =
        let myBigNumber = (the Integer 18446744073709551615 + 1) in
        putStrLn $ "Hello, Homebrew! This is a big number: " ++ ( show $ myBigNumber )
    IDRIS

    system bin/"idris2", "hello.idr", "-o", "hello"
    assert_equal "Hello, Homebrew! This is a big number: 18446744073709551616",
                 shell_output("./build/exec/hello").chomp
  end
end
