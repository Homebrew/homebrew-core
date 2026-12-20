class Flow < Formula
  desc "Static type checker for JavaScript"
  homepage "https://flow.org/"
  url "https://github.com/meta/flow/archive/refs/tags/v0.349.0.tar.gz"
  sha256 "0ab478fd7c246173197c29d91b3de289eea5b1120881d1bd5a37e2e99b192d06"
  license "MIT"
  head "https://github.com/meta/flow.git", branch: "main"

  bottle do
    manifest_sha256 "ca926fe6cd85b473ab3cc431a9ece55ca69cc1892c2af0bdfdde989f08ba5c00"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8aa1a27a5342e35e92af4620d00d516bcc5c1ee163d783a0077b87dff519bd1a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4057eb31c9ac3977d62a1cad5fb83765de6eeef66874434c4bbe1940489443d7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3bf2379b2489b895ac19d092277337b5b6aa0f1f7ed84a33f76850d130016757"
    sha256 cellar: :any,                 arm64_linux:       "bfadec7efd2d05354ae96260d7023106c328ace2e23c656576e69d3a1a74d9db"
    sha256 cellar: :any,                 x86_64_linux:      "cb018226602e0770545bd48544a12be5b5cf5350a6d18d9fe498e80b416d9a7e"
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
