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
    manifest_sha256 "16b18ec65d8747af1a1260959452b94b73ead72bd03f6bae4cc1987c5f742269"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7f4a5976e43a47258e3a671c452c18d27e2608b4b8ca85bf711e3ff724165675"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7f4a5976e43a47258e3a671c452c18d27e2608b4b8ca85bf711e3ff724165675"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7f4a5976e43a47258e3a671c452c18d27e2608b4b8ca85bf711e3ff724165675"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "00559a190d7d04f82e3c96d0345b282e49cb3462acab8cfbbb87baac1d231843"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "00559a190d7d04f82e3c96d0345b282e49cb3462acab8cfbbb87baac1d231843"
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
