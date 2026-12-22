class Flow < Formula
  desc "Static type checker for JavaScript"
  homepage "https://flow.org/"
  url "https://github.com/meta/flow/archive/refs/tags/v0.350.0.tar.gz"
  sha256 "450705d576c19ccab59c2f7db38df8abe0480e96212d5263c1654d55cdfb79a5"
  license "MIT"
  head "https://github.com/meta/flow.git", branch: "main"

  bottle do
    manifest_sha256 "b682b7dfdafb2006c0a8e9958d0ccc4162edec7addd2a1664bc8ff148df3af21"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "28183118a7d07c873148c2f0d5a7db62ea1df001e88c12a6a3780b7d1df4724c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5bce21c71e6161960a344df75dd4185817ed5103ef4dfc9a15e509a409936e24"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d04b6681951afe26e617704d759c1838a7b956a0bf480d936f2f78e34667d63c"
    sha256 cellar: :any,                 arm64_linux:       "17a90fdbbaa008a8785624f9e0f286fa5a8ee49f9de5f77847646115b3d7eb1f"
    sha256 cellar: :any,                 x86_64_linux:      "f057bb80a5de066e80050884ceb6037c5bdb21fdd985e042760041a230dfbd06"
  end

  depends_on "rust" => :build

  conflicts_with "flow-cli", "flow-control", because: "both install `flow` binaries"

  allow_network_access! :test

  def fetch
    # TODO: Try removing generate-lockfile in next release. cargo fails with current Cargo.lock.
    system "cargo", "generate-lockfile", "--manifest-path", "rust_port/crates/flow_cli/Cargo.toml"
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "rust_port/crates/flow_cli/Cargo.toml"
  end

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
