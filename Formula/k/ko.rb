class Ko < Formula
  desc "Build and deploy Go applications on Kubernetes"
  homepage "https://ko.build"
  url "https://github.com/ko-build/ko/archive/refs/tags/v0.19.2.tar.gz"
  sha256 "fd032016f8f121f39908302e9bb5bb5e2458c894ea8eb0aa9fc1a440c3ca4eb0"
  license "Apache-2.0"
  head "https://github.com/ko-build/ko.git", branch: "main"

  bottle do
    manifest_sha256 "09838e64f1bd61394ad0f19d05985f0bfe38df0ae559a8e320836b791e735af2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6ffad409129e124d55095772806ad88854da785f34b5089c8819196fbb620449"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6ffad409129e124d55095772806ad88854da785f34b5089c8819196fbb620449"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6ffad409129e124d55095772806ad88854da785f34b5089c8819196fbb620449"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "73e99055dc4940a6c82ad2dcfc344d336db94d2c3a13b575ebe612542400e7ef"
    sha256 cellar: :any,                 x86_64_linux:      "a9ce80bc1da80d57462b4ab09cbce6b68c5c0bd542212ef69bf6c3dda77d4365"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X github.com/google/ko/pkg/commands.Version=#{version}")

    generate_completions_from_executable(bin/"ko", shell_parameter_format: :cobra)
  end

  test do
    output = shell_output("#{bin}/ko login reg.example.com -u brew -p test 2>&1")
    assert_match "logged in via #{testpath}/.docker/config.json", output
  end
end
