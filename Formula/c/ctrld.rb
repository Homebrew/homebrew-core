class Ctrld < Formula
  desc "Highly configurable, multi-protocol DNS forwarding proxy"
  homepage "https://github.com/Control-D-Inc/ctrld"
  url "https://github.com/Control-D-Inc/ctrld/archive/refs/tags/v1.5.12.tar.gz"
  sha256 "88eb433c154ec621b59baebf33a2c0b2f3eb4d7881c32cc1e428b679d01c3c7f"
  license "MIT"

  bottle do
    manifest_sha256 "9f92601f2f00ab5c8aa2f6d9ce95e0a71e02aa760d2dc8c717d916c4fa49d1b5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ab4dfa2bb9ed9285e096ac6b8bf1fa39f7b4c466dbee936476ad298df07e403b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4b2b599ede4a8abc2fb1a04236bd331607a3379262a0ee137721d6b7f1210e1d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "881190aa3c5dc63a950b57e00472b408d6dbbc34771283bd32a622589cbe8dc6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0b1e1e08c7dfd43043698a2bebb99e98793dd1172bfbb335ff7f4a6a0a9fec47"
    sha256 cellar: :any,                 x86_64_linux:      "185ce7ea968cd4cdfed6701bf95e68bf2c1a6f70e6fd422fa2d02d3199b3243a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/Control-D-Inc/ctrld/cmd/cli.version=#{version}
      -X github.com/Control-D-Inc/ctrld/cmd/cli.commit=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/ctrld"
    generate_completions_from_executable(bin/"ctrld", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ctrld --version")

    output_log = testpath/"output.log"
    with_test_process(bin/"ctrld", "start", [:out, :err] => output_log.to_s) do
      sleep 3
      assert_match "Please relaunch process with admin/root privilege.", output_log.read
    end
  end
end
