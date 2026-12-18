class Flow < Formula
  desc "Static type checker for JavaScript"
  homepage "https://flow.org/"
  url "https://github.com/meta/flow/archive/refs/tags/v0.348.0.tar.gz"
  sha256 "2c8bd4a3f4dcd100dc791554041903dd705aac9ec4bdce96be2610b616b8ba5a"
  license "MIT"
  head "https://github.com/meta/flow.git", branch: "main"

  bottle do
    manifest_sha256 "07fa431b548992ad2abdba933943b93e8dbee98523dd65054d6b77d5a87d5eb0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e0b5b69154a6349f5472f47555c73703ae23f95ede27758dad0bbb7b7a1601b4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a06fc417e92c80dddefa1ed17f8dd9d805359274c7098661d22b0e7f8ba8b142"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "880fb5b7868848c0963b462c6e931a55b3767971d872b7b8f8ad6f20393b1476"
    sha256 cellar: :any,                 arm64_linux:       "5aebca82857ab617a7c64a2c45ebae489d4916bffce5d0ae1e89a2860f386545"
    sha256 cellar: :any,                 x86_64_linux:      "d6815e6b93b36c6dc3be21a9ca0b3d74b799c430bd1aa7ecbbff67bd8d6b7bdc"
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
