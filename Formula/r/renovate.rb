class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.12.1.tgz"
  sha256 "455779badcd94e8f1ae473ffb44c066b9f497cdf64b85287292e133f9f239432"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "9ccb222a521588ded2aab90039a4dbf4d8c7c1a8f4e9d721b83e54b36f355939"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b33898672b990608681639befb29ee186b40c3a94e7ae0fd6dc8572342dd74f8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b33898672b990608681639befb29ee186b40c3a94e7ae0fd6dc8572342dd74f8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b33898672b990608681639befb29ee186b40c3a94e7ae0fd6dc8572342dd74f8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bd4d93b76b767c0fb15fa57bbd1dc0660c67cfb981444142cb43bb3947386c3f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "bd4d93b76b767c0fb15fa57bbd1dc0660c67cfb981444142cb43bb3947386c3f"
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
