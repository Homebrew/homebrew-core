class Flow < Formula
  desc "Static type checker for JavaScript"
  homepage "https://flow.org/"
  url "https://github.com/meta/flow/archive/refs/tags/v0.351.0.tar.gz"
  sha256 "2bdfd8f4e4eca37bde8a0c6c875d385ef366d7b81d159c926b17c4ab88f8489f"
  license "MIT"
  head "https://github.com/meta/flow.git", branch: "main"

  bottle do
    manifest_sha256 "2551069c5eb535ed883999721669472a19a4f111069579979c9d45cbe3404ff6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e3f42e1fa6aba83c25d6f4ac2aed9956f60385074c8fdcdd15ef8d6cfb3c23fb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "516bef79273e78b09dd4e9395981566786e71d4f2d8a38465f3325198ad3c03f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6f03220b6da110896734ae95aff275e3ceeb4940a370b95639a32f397d94cc41"
    sha256 cellar: :any,                 arm64_linux:       "c057b0a0160550f2d809c6858d713cc9969fa3c3a017bea13aa63c9291951663"
    sha256 cellar: :any,                 x86_64_linux:      "a442f0e2625e7bc756304bb15d070db8b4794c67f289ad407ecf5b5a8707d48d"
  end

  depends_on "rust" => :build

  conflicts_with "flow-cli", "flow-control", because: "both install `flow` binaries"

  allow_network_access! :test

  def fetch
    # TODO: Try removing generate-lockfile in next release. cargo fails with current Cargo.lock.
    system "cargo", "generate-lockfile"
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["RUSTC_BOOTSTRAP"] = "1"
    system "cargo", "install", *std_cargo_args(path: "crates/flow_cli")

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
