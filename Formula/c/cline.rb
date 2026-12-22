class Cline < Formula
  desc "AI-powered coding agent for complex work"
  homepage "https://cline.bot"
  url "https://registry.npmjs.org/cline/-/cline-3.0.3.tgz"
  sha256 "760e4c66e4ead40db61f89ad4433546a33507f8182e02d000cf1fe6809e635b3"
  license "Apache-2.0"

  livecheck do
    skip "Newer versions use non-FOSS @anthropic-ai/claude-agent-sdk"
  end

  bottle do
    manifest_sha256 "6b1953d09da96ebb7cd21a5198ae25ceff8c46cf34eb5cfe8c79adb18b235a13"
    sha256                               arm64_tahoe:   "43511eb558407a9c59a2c2c12c4cdb2975ad9bb704b011dee64ac64a71bcf79c"
    sha256                               arm64_sequoia: "43511eb558407a9c59a2c2c12c4cdb2975ad9bb704b011dee64ac64a71bcf79c"
    sha256                               arm64_sonoma:  "43511eb558407a9c59a2c2c12c4cdb2975ad9bb704b011dee64ac64a71bcf79c"
    sha256 cellar: :any_skip_relocation, sonoma:        "09cc546ab926dd32d70d4e0f08182709c1b6f047399aeee7226be413003c688c"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "dc33d4c0597c3ed3bd43f0c2310aca0e139bbb980c5562a9c2a547e2696a6d86"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "d842c6784f15fe26881c0d6ac7cfa1dd67bc9149e39968145f90996ce7f04564"
  end

  # As of 3.0.4, cline has a required dependency on non-FOSS @anthropic-ai/claude-agent-sdk
  # via cline -> @cline/llms -> ai-sdk-provider-claude-code -> @anthropic-ai/claude-agent-sdk
  #
  # Also, as of 3.x, npm just installs pre-built binaries so formula no longer meets policy.
  # Compiling binaries requires Bun which is not available in Homebrew/core.
  # Ref: https://github.com/cline/cline/blob/main/sdk/apps/cli/DISTRIBUTION.md
  deprecate! date: "2026-05-18", because: "uses non-FOSS @anthropic-ai/claude-agent-sdk and pre-built binaries"
  disable! date: "2027-05-18", because: "uses non-FOSS @anthropic-ai/claude-agent-sdk and pre-built binaries"

  depends_on "node"

  on_macos do
    depends_on maximum_macos: :tahoe # doesn't run on macOS 27 and unable to update
  end

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match "Unauthorized", shell_output("#{bin}/cline task --json --plan 'Hello World!'", 1)
  end
end
