class Flow < Formula
  desc "Static type checker for JavaScript"
  homepage "https://flow.org/"
  url "https://github.com/meta/flow/archive/refs/tags/v0.353.0.tar.gz"
  sha256 "97491bdebdeb71fe7b6e49a62eefe711b9e1da251d9ee8d4f04498e6015a66c9"
  license "MIT"
  head "https://github.com/meta/flow.git", branch: "main"

  bottle do
    manifest_sha256 "d67be884189d6bed153703926f358765215070bb077d22cc23679413133602cd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "74faf87741451f9a5ac7f2307cd27b490d0e09a83058a425d5c10d5946844ac7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f7bc03b04f11c892622c55c1d5c2f012a9e7c006fab9223067a44653ed44cb46"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "985773fa49efbcc1a140f151049cfe0ee1c2461d12879b40dae1b806505600ef"
    sha256 cellar: :any,                 arm64_linux:       "01451259c7960e582f0416668cea55180ab66c872e959fd15dbce30040e39238"
    sha256 cellar: :any,                 x86_64_linux:      "915bad816d37ea5fe57b379e7a9d54aba41a43a0bd8a5ac04057399671dc2e90"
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
