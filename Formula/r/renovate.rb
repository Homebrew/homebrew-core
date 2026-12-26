class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.49.6.tgz"
  sha256 "3e1c7b594308f4daa934ba6a732965e45a2752cd2ca18f9b098c2b2eb1c5c76b"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "5b2423dfaf582ef2fd3585387bfd6dde547f4bf44d8f740614f32d687fc746fb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "01d747caf46f9a069f8218e4da0437da4c1f3abd6df90be37e21bf6045fa705d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "01d747caf46f9a069f8218e4da0437da4c1f3abd6df90be37e21bf6045fa705d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "01d747caf46f9a069f8218e4da0437da4c1f3abd6df90be37e21bf6045fa705d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "85eda84d54b2885ac8c4f29bb5e4513533f9c62ce97580dc88fe2ed1a1df4464"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "85eda84d54b2885ac8c4f29bb5e4513533f9c62ce97580dc88fe2ed1a1df4464"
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
