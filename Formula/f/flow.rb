class Flow < Formula
  desc "Static type checker for JavaScript"
  homepage "https://flow.org/"
  url "https://github.com/meta/flow/archive/refs/tags/v0.346.0.tar.gz"
  sha256 "c849ee02a77de1cc3209ec1aa0ce441b875a3c386d7c3da620fd25daec4f0139"
  license "MIT"
  head "https://github.com/meta/flow.git", branch: "main"

  bottle do
    manifest_sha256 "0ffd4dda586f82743c669bedc14c0c9b08c8e20956795cb437ac5378ff5b2388"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a03ec1d7f5114677286d41140fedfca5a5c4fbcdebe0a76cad6e28e61f70a39d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dda6919a2b4e90aed3e6696f32da360241689962435e3bef445b0b6787f73c43"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9d59438bf2966fcdfabbdd81e6016c745c0c9c0c3f178891d231a5325a467af4"
    sha256 cellar: :any,                 arm64_linux:       "61b83bd0b06b7222a4dcb971b8b0563f5d1ca9e440b1f610c0d95abdb61ab216"
    sha256 cellar: :any,                 x86_64_linux:      "bb2b1da60b366811c15e8317e5e2cb299d72d12d4b8997e2b231b12fc472443c"
  end

  depends_on "rust" => :build

  conflicts_with "flow-cli", "flow-control", because: "both install `flow` binaries"

  def install
    ENV["RUSTC_BOOTSTRAP"] = "1"
    system "cargo", "install", *std_cargo_args(path: "rust_port/crates/flow_cli")

    # Resulting binary name is `flow_cli` but in the release artifacts it is renamed to `flow`
    # https://github.com/meta/flow/blob/main/.github/workflows/build_and_test.yml
    mv bin/"flow_cli", bin/"flow"

    bash_completion.install "resources/shell/bash-completion" => "flow-completion.bash"
    zsh_completion.install_symlink bash_completion/"flow-completion.bash" => "_flow"
  end

  test do
    system bin/"flow", "init", testpath
    (testpath/"test.js").write <<~JS
      /* @flow */
      var x: string = 123;
    JS
    expected = /Found 1 error/
    assert_match expected, shell_output("#{bin}/flow check #{testpath}", 2)
  end
end
