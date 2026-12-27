class HackBrowserData < Formula
  desc "Command-line tool for decrypting and exporting browser data"
  homepage "https://github.com/moonD4rk/HackBrowserData"
  url "https://github.com/moonD4rk/HackBrowserData/archive/refs/tags/v1.3.1.tar.gz"
  sha256 "deb096679a8866baf98bdec4e10df524db75310628340eb7f2d35f01bc89ca8f"
  license "MIT"
  head "https://github.com/moonD4rk/HackBrowserData.git", branch: "main"

  bottle do
    manifest_sha256 "97d822daec8b75b0cb5d15188503fc4da9a336cd19d2a88a54fd86e901271e95"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9a7717a2feffba6a5c6ab44d3b5d59352af1f60d75b3bf211f1feaad96fcc086"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9a7717a2feffba6a5c6ab44d3b5d59352af1f60d75b3bf211f1feaad96fcc086"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9a7717a2feffba6a5c6ab44d3b5d59352af1f60d75b3bf211f1feaad96fcc086"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f54eb3d2d37393f41368dbc38a15de9c23b2626d35c9b05e1bad97455c6e2239"
    sha256 cellar: :any,                 x86_64_linux:      "6e7e431f381882b43a3aa80a66b268acac7c24f90925f5e15ca64b25572d7a67"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.buildDate=#{time.iso8601}
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/hack-browser-data"

    generate_completions_from_executable(bin/"hack-browser-data", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hack-browser-data version")

    output = shell_output("#{bin}/hack-browser-data -b chrome -f json --dir #{testpath}/results 2>&1")
    assert_match "[WRN] no browsers found\n", output
  end
end
