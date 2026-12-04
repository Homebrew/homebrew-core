class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.14.1.tgz"
  sha256 "b8dc0740102510699827fd5e9c039423c1c185ba1c970c61cbd7aa654c8ae9b0"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "26db24beb229d4298276074b356adafda631ad62c104681caf8e906ad6d1ccb7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d48ebb12d1159486c2d01b7fe6a0064ae6cc0fbc6b9c49165aaba526a95895c9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d48ebb12d1159486c2d01b7fe6a0064ae6cc0fbc6b9c49165aaba526a95895c9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d48ebb12d1159486c2d01b7fe6a0064ae6cc0fbc6b9c49165aaba526a95895c9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "920475ea220791dd58fe86a63f23da8c7f241aa660630fa27a8c5261eb23131f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "920475ea220791dd58fe86a63f23da8c7f241aa660630fa27a8c5261eb23131f"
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
