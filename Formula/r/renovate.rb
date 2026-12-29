class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.57.0.tgz"
  sha256 "38780f6f9ca23ca7305b7476669d1b81b48baae3250ea356351c3a05347fbf4a"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "ec05a6aa1d7f284f149b898875b1b40e7d35123e182705336ec5c7f217569f54"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "863253a010d526d041be85c784b9c65e5c97fb60decdb69408e836b8449f409a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "863253a010d526d041be85c784b9c65e5c97fb60decdb69408e836b8449f409a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "863253a010d526d041be85c784b9c65e5c97fb60decdb69408e836b8449f409a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "49612ee0cd36a76ca65e8cb3c32f9c7ae2be26d1f587716407c4ca0b2006108f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "49612ee0cd36a76ca65e8cb3c32f9c7ae2be26d1f587716407c4ca0b2006108f"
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
