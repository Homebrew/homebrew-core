class Flow < Formula
  desc "Static type checker for JavaScript"
  homepage "https://flow.org/"
  url "https://github.com/meta/flow/archive/refs/tags/v0.347.0.tar.gz"
  sha256 "43fbd9cabd0f122a83aa683345cca5ecdc881e45c301c948a3234f5ea05a558f"
  license "MIT"
  head "https://github.com/meta/flow.git", branch: "main"

  bottle do
    manifest_sha256 "202311d67ff17829e7e5dc1a5fc40cc603653327dfb7af04e5424bf8cda9e26e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9ec034cd2a998d4c641d5112e5f3372a9867a4d42e21ad2bcc66aa4b5c8938c4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "70b962576ddb0e8e0869c76d6af606f5fa933f19d5a2d9f7d0772a9ac4d4a312"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3e2c218dc98e852a5165a35f62a88826e97d34e563d25c9c95ce236f97844607"
    sha256 cellar: :any,                 arm64_linux:       "10f5ecb07ea58c8371d1aff23abdf70ca1d97d41e48f60ad5639d17c9de839d4"
    sha256 cellar: :any,                 x86_64_linux:      "103202942d6cc2718ea4f926f4036c313018b9b6ae084d6146181f58d6a89d04"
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
