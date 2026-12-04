class Flow < Formula
  desc "Static type checker for JavaScript"
  homepage "https://flow.org/"
  url "https://github.com/meta/flow/archive/refs/tags/v0.344.0.tar.gz"
  sha256 "f592f41b5ba0d7f572f14bd2fe9eb31d02ce2c380571d43e4ec00b92b9b6ac19"
  license "MIT"
  head "https://github.com/meta/flow.git", branch: "main"

  bottle do
    manifest_sha256 "145160ad61897b28bd3df4a95d4255644b8c33b6a5f3777c3c04b2c127fa973d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3c298147ef4f7231f50dcd137106dae0ecbbeaeb35f823707607da166686ec76"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d51eb35e8393a53b472615d2615380f00efa3ad8f46ff9055c5b74848a4c48b1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "092c48fae47c7dd516ee3002e2919061bf75d81b04b45e3d9c8d3e2392106718"
    sha256 cellar: :any,                 arm64_linux:       "06cf906ec3fecabcb9e3526f6f39c23b4220b7cbee063b05a3a01c34b89bee03"
    sha256 cellar: :any,                 x86_64_linux:      "807e30fc6a54bfcd3206b61baf657eec59c8bfa4848a93d7b5f62f26b3c3fa7d"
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
