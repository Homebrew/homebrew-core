class Redress < Formula
  desc "Tool for analyzing stripped Go binaries compiled with the Go compiler"
  homepage "https://github.com/goretk/redress"
  url "https://github.com/goretk/redress/archive/refs/tags/v1.2.106.tar.gz"
  sha256 "fd0acbbe6ee8b1d856857c0ca4fc62254f1168333841940c69f899a3a3a1318f"
  license "AGPL-3.0-only"
  head "https://github.com/goretk/redress.git", branch: "develop"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1780fce498cd33919359dfcc6ea78ad924eb72b635595097cb945a2625a66142"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "09b786c4faf1ad9424fc25481f209b398d62adf583879bfb492f7f1064f1c4a6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6ade97a615e220960a08ceb88ea3f42209252738543536eace7fa5a00268ee57"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "26bbd1ebf4bf141856306a97929c3fc3946fbe8658a71d9c395725fe1da1d0d0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3cf9a881abc01c33316c972f1270a260f77bbdf637b50eb5f7f6a9171e556f67"
    sha256 cellar: :any,                 x86_64_linux:      "e0bff87eb3b217226877d8957e8b544aac4d8361d2d0262e5fdc903e807fdb34"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # https://github.com/goretk/redress/blob/develop/Makefile#L11-L14
    gore_version = File.read(buildpath/"go.mod").scan(%r{goretk/gore v(\S+)}).flatten.first

    ldflags = %W[
      -X main.redressVersion=#{version}
      -X main.goreVersion=#{gore_version}
      -X main.compilerVersion=#{Formula["go"].version}
    ]

    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"redress", shell_parameter_format: :cobra)
  end

  test do
    assert_match "Version:  #{version}", shell_output("#{bin}/redress version")

    test_bin_path = bin/"redress"
    output = shell_output("#{bin}/redress info '#{test_bin_path}'")
    assert_match "Build ID", output
  end
end
