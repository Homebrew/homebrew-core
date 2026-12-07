class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.15.6.tgz"
  sha256 "be847a0f6da8e6c223cc0fa0bf6d5fb37fc77f3df364f5ef7d820688dc83d646"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "65245d1f50ff40340203987d666c049dabe5a350d0ce37c4b2318e49a9214905"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cbd028941aba89b20afa79af71d0f393d055ddbb4fbea77a11f57982771ec536"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cbd028941aba89b20afa79af71d0f393d055ddbb4fbea77a11f57982771ec536"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cbd028941aba89b20afa79af71d0f393d055ddbb4fbea77a11f57982771ec536"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "db4e4cdae7070a5713760ddc658174cab2947f5ad3dc6c5aa07e55777c07ef6c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "db4e4cdae7070a5713760ddc658174cab2947f5ad3dc6c5aa07e55777c07ef6c"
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
