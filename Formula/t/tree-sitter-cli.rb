class TreeSitterCli < Formula
  desc "Parser generator tool"
  homepage "https://tree-sitter.github.io"
  url "https://github.com/tree-sitter/tree-sitter/archive/refs/tags/v0.27.3.tar.gz"
  sha256 "4aa0c32f52ea3088a26e96caded6c663ff8f10069a0e11011f15f320c0e0e0d7"
  license "MIT"
  compatibility_version 1
  head "https://github.com/tree-sitter/tree-sitter.git", branch: "master"

  livecheck do
    formula "tree-sitter"
  end

  bottle do
    manifest_sha256 "2ca0a56a10f597ac8aa45844048f559af403263615a7328fb023d1db5ccb0874"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4344e9133aec909fa8b67495d42dab694c8d5cf09e3d5146c42e774aadafc6f2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f9e78f0149bb2daa38d82b2ebf1885a2cce45b0286a9b05d629c98f635bbf7f9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3c193373d5fe8c711a0e1ccf068d10051eaddf4cbe5c20a8967014cdd5d9b0d1"
    sha256 cellar: :any,                 arm64_linux:       "5674ee19c46bae82370cab57a8ec0efba2154a68a478a52ce82ffe491ea1178f"
    sha256 cellar: :any,                 x86_64_linux:      "e5bd60ccb562561e614966756a4b825692548aef00b422212212fcf6e1b4dd98"
  end

  depends_on "rust" => :build
  depends_on "node" => :test

  uses_from_macos "llvm" => :build

  link_overwrite "bin/tree-sitter"
  link_overwrite "etc/bash_completion.d/tree-sitter"
  link_overwrite "share/fish/vendor_completions.d/tree-sitter.fish", "share/zsh/site-functions/_tree-sitter"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")
    generate_completions_from_executable(bin/"tree-sitter", "complete", shell_parameter_format: :arg)
  end

  test do
    # a trivial tree-sitter test
    assert_equal "tree-sitter #{version}", shell_output("#{bin}/tree-sitter --version").strip

    # test `tree-sitter generate`
    (testpath/"grammar.js").write <<~JS
      module.exports = grammar({
        name: 'YOUR_LANGUAGE_NAME',
        rules: {
          source_file: $ => 'hello'
        }
      });
    JS
    system bin/"tree-sitter", "generate", "--abi=latest"

    # test `tree-sitter parse`
    (testpath/"test/corpus/hello.txt").write <<~EOS
      hello
    EOS
    parse_result = shell_output("#{bin}/tree-sitter parse #{testpath}/test/corpus/hello.txt").strip
    assert_equal("(source_file [0, 0] - [1, 0])", parse_result)

    # test `tree-sitter test`
    (testpath/"test/corpus/test_case.txt").write <<~EOS
      =========
        hello
      =========
      hello
      ---
      (source_file)
    EOS
    system bin/"tree-sitter", "test"
  end
end
