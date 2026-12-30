class Flow < Formula
  desc "Static type checker for JavaScript"
  homepage "https://flow.org/"
  url "https://github.com/meta/flow/archive/refs/tags/v0.354.0.tar.gz"
  sha256 "93374a235cde52680453e7bdebcb6c48720c22fff29bc8e112ddf378c71d3d74"
  license "MIT"
  head "https://github.com/meta/flow.git", branch: "main"

  bottle do
    manifest_sha256 "905148b0f7b80369be8b460978f3585e701c97ab41f0b991e45207297da4ec00"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a9f2b442c4f72b6ea83ed96632d3f3c25e8c50e0cae0b40e23c666ca3f9c5046"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "97e5bf504c14719c33a527f938a91f29edb179f88ac0562628798f2fca5c1c90"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "43932f391d1e829e8d04755315e21a9afd96c3b0947abb22055e51c2f0e4d52b"
    sha256 cellar: :any,                 arm64_linux:       "2675d234ed76cef7a73a6a331680d2c981a7d451d89098891d628f10bc9965aa"
    sha256 cellar: :any,                 x86_64_linux:      "63b1e0554cb85c27b87529f28290b4aec09f1de23d65b72bda3ff0e1d845e6aa"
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
