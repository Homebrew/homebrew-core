class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.5.0.tgz"
  sha256 "183c410d97a87a793f3b6ffb4591acd9e38fa92272774516b7726a61c193d555"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "1621a8c5f01a96e6ec6dc201448c8f2bf2874d88afa79798c1d44fd0118684ca"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f8a18e6f1a70919b6a3d9f3ccf0dfa1a8342a3413ab7e767634618033d2a2157"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f8a18e6f1a70919b6a3d9f3ccf0dfa1a8342a3413ab7e767634618033d2a2157"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f8a18e6f1a70919b6a3d9f3ccf0dfa1a8342a3413ab7e767634618033d2a2157"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bcbe6360be4ea5f084d877d652d0d82147b02a56c81b17dc19c90cdcb7de539d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "bcbe6360be4ea5f084d877d652d0d82147b02a56c81b17dc19c90cdcb7de539d"
  end

  depends_on "node"

  uses_from_macos "git", since: :monterey # needs git >= 2.33.0 (Apple Git-136)

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    # Renovate filters child env vars, so Homebrew's git shim cannot run.
    ENV.remove "PATH", HOMEBREW_SHIMS_PATH/"shared"
    system bin/"renovate", "--platform=local", "--enabled=false"
  end
end
