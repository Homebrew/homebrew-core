class Labctl < Formula
  desc "CLI tool for interacting with iximiuz labs and playgrounds"
  homepage "https://labs.iximiuz.com/playgrounds"
  url "https://github.com/iximiuz/labctl/archive/refs/tags/v0.1.128.tar.gz"
  sha256 "ebc0d483e3c3337e031513a95473597acfda7e5614f7477e5f22320a816d95bc"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "178aac171ba1364596061403893140a11c7c7eca1caeb060b654878cfacfffa4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "023d3ba83cf0e36819bb3aeb85764d65a6b4b05b7f1c19e443f69bb8933bbfae"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "023d3ba83cf0e36819bb3aeb85764d65a6b4b05b7f1c19e443f69bb8933bbfae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "023d3ba83cf0e36819bb3aeb85764d65a6b4b05b7f1c19e443f69bb8933bbfae"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e63a236c9e7af5c574335db8fb29a9a6e1015ca3e5685b395cd4ab3849e353d7"
    sha256 cellar: :any,                 x86_64_linux:      "b0504eeb9344532e060f1054200dc5783ed0fd744e7dac7aa65295421465e9cb"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"labctl", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/labctl --version")

    assert_match "Not logged in.", shell_output("#{bin}/labctl auth whoami 2>&1")
    assert_match "authentication required.", shell_output("#{bin}/labctl playground list 2>&1", 1)
  end
end
