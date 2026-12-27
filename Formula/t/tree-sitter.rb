class TreeSitter < Formula
  desc "Incremental parsing library"
  homepage "https://tree-sitter.github.io/"
  url "https://github.com/tree-sitter/tree-sitter/archive/refs/tags/v0.27.3.tar.gz"
  sha256 "4aa0c32f52ea3088a26e96caded6c663ff8f10069a0e11011f15f320c0e0e0d7"
  license "MIT"
  compatibility_version 2
  head "https://github.com/tree-sitter/tree-sitter.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "3bc1e068a7d9e22115644597db1aa719ab330ac4de07412e4f0ef58d1ab8622c"
    sha256 cellar: :any, arm64_golden_gate: "e2c2e4bd16eb8f8be1ccc72d64f7ef94b612d8d3ad0fca0df506dc491573abbe"
    sha256 cellar: :any, arm64_tahoe:       "7240c6508d26eedb8b97131fb6e87cb0fe33fb5892ef75b718ea7282043e2fc9"
    sha256 cellar: :any, arm64_sequoia:     "a1691cdc176aa1f0eb6bd492881f28ea2975542688f74d3324ac25a7d5c09612"
    sha256 cellar: :any, arm64_linux:       "efa6e6e43dea066b9b9d7faa08f15098125f6d56e09c8fabb6ebd8d619f507a9"
    sha256 cellar: :any, x86_64_linux:      "84549014840c971fc490e95dc5cb80fb308c16f183f648e3b1ad67954ec9cd02"
  end

  deny_network_access!

  def install
    system "make", "install", "AMALGAMATED=1", "PREFIX=#{prefix}"
  end

  def caveats
    <<~EOS
      This formula now installs only the `tree-sitter` library (`libtree-sitter`).
      To install the CLI tool:
        brew install tree-sitter-cli
    EOS
  end

  test do
    (testpath/"test_program.c").write <<~C
      #include <stdio.h>
      #include <string.h>
      #include <tree_sitter/api.h>
      int main(int argc, char* argv[]) {
        TSParser *parser = ts_parser_new();
        if (parser == NULL) {
          return 1;
        }
        // Because we have no language libraries installed, we cannot
        // actually parse a string successfully. But, we can verify
        // that it can at least be attempted.
        const char *source_code = "empty";
        TSTree *tree = ts_parser_parse_string(
          parser,
          NULL,
          source_code,
          strlen(source_code)
        );
        if (tree == NULL) {
          printf("tree creation failed");
        }
        ts_tree_delete(tree);
        ts_parser_delete(parser);
        return 0;
      }
    C
    system ENV.cc, "test_program.c", "-L#{lib}", "-ltree-sitter", "-o", "test_program"
    assert_equal "tree creation failed", shell_output("./test_program")
  end
end
