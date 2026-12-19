class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.43.1.tgz"
  sha256 "ee6992dfc3822fce4c519af8e73ffc237cf74f8e56b82b9237a020c133ae2659"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "8f800152cf4a4c311756cf70c94f8ea32a37b784f043265f8c38c5411878496f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "733b304a7108547a734a9e55ba4a49296f95c97d3144d7acf923dcc469e2a57b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "733b304a7108547a734a9e55ba4a49296f95c97d3144d7acf923dcc469e2a57b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "733b304a7108547a734a9e55ba4a49296f95c97d3144d7acf923dcc469e2a57b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fe09adeebf4debcf7478eabf41becdcd291837fdc649814997ae3e39342d2363"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "fe09adeebf4debcf7478eabf41becdcd291837fdc649814997ae3e39342d2363"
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
