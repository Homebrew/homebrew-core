class Termshot < Formula
  desc "Creates screenshots based on terminal command output"
  homepage "https://github.com/homeport/termshot"
  url "https://github.com/homeport/termshot/archive/refs/tags/v0.6.1.tar.gz"
  sha256 "40abea3c9ae604f3c2cdc7e2a623bf6063c6b1c504a70c5e3a1b8457dbdd2fbc"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "48f18ce6c42fdfcc945a9ba93844a09f52aff45a796e183d2b7e2cb8ea983da2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a2715875532b6df8bff48b9e3d92f91f15d7e06bc95878bc5d642bb08328d715"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a2715875532b6df8bff48b9e3d92f91f15d7e06bc95878bc5d642bb08328d715"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a2715875532b6df8bff48b9e3d92f91f15d7e06bc95878bc5d642bb08328d715"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5c03fc098871f408eaed7018e2d03fc656bc1e4bc2265fd33136aec312b618ef"
    sha256 cellar: :any,                 x86_64_linux:      "66ce00769b63a53a7dfeb472fb2b375c971bb45277ffb6c2c4eddc2c8e09accb"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/homeport/termshot/internal/cmd.version=#{version}]
    system "go", "build", *std_go_args(ldflags:), "./cmd/termshot"
    generate_completions_from_executable(bin/"termshot", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/termshot --version")

    system bin/"termshot", "-f", "brew.png", "--", "termshot"
    assert_path_exists testpath/"brew.png"
  end
end
