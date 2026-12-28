class Renovate < Formula
  desc "Automated dependency updates. Flexible so you don't need to be"
  homepage "https://github.com/renovatebot/renovate"
  url "https://registry.npmjs.org/renovate/-/renovate-45.56.0.tgz"
  sha256 "9b35c7d79a4804816becdf5e799c0ddf103be9f862769618fd36e0ba9b423e3c"
  license "AGPL-3.0-only"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "e4c328dcab1e59ba7c7782233016a06bf02aa8d7020fdf9d126c72b2de31a2ef"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "345ccbe7a017dab016d42d81dbc8c86d1eab0cf7a8d894e1eab7952bd43e6d28"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "345ccbe7a017dab016d42d81dbc8c86d1eab0cf7a8d894e1eab7952bd43e6d28"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "345ccbe7a017dab016d42d81dbc8c86d1eab0cf7a8d894e1eab7952bd43e6d28"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2ada959b25c8f46837591d93bd9f4a42d19d0da846b7211a588704229724fd24"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2ada959b25c8f46837591d93bd9f4a42d19d0da846b7211a588704229724fd24"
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
