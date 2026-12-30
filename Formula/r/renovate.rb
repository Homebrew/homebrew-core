class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.57.3.tgz"
  sha256 "011cd999ad0079341b6c1f5c0d105bdc487af5960b0eeffa836461ead5ed0e50"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "7d68814f6eb772c27526548adcc65752924f2abaf990371febd1d49ebd5f3e59"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8d3e5100ec24c192a7b12a0a143a387a362c09a697030c1876347f48794ad0ff"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8d3e5100ec24c192a7b12a0a143a387a362c09a697030c1876347f48794ad0ff"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8d3e5100ec24c192a7b12a0a143a387a362c09a697030c1876347f48794ad0ff"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "333bd8d817521156cfb4f4e0fa14f3a10c20d86aa19d73c20470012de0002ae0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "333bd8d817521156cfb4f4e0fa14f3a10c20d86aa19d73c20470012de0002ae0"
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
