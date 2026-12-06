class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.15.1.tgz"
  sha256 "5cf9d2cd7f0ed21c04a5b13c4eb5cd0588587b64f0c4a03632f0353f673c647f"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "960ffcb00ef2902af19d9b52bcd82cd6f44f533031b127521a8b7e2ce842f661"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "11ae3e5cb7375dbad823ca2840dc1434e4873c1e0240d6c647ce040f9a832b07"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "11ae3e5cb7375dbad823ca2840dc1434e4873c1e0240d6c647ce040f9a832b07"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "11ae3e5cb7375dbad823ca2840dc1434e4873c1e0240d6c647ce040f9a832b07"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c015532e337e250dd540ddb55a43c0e478863f1c784d1699b68fba3401bad38f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c015532e337e250dd540ddb55a43c0e478863f1c784d1699b68fba3401bad38f"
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
