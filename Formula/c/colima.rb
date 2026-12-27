class Colima < Formula
  desc "Container runtimes on MacOS (and Linux) with minimal setup"
  homepage "https://colima.run"
  url "https://github.com/abiosoft/colima.git",
      tag:      "v0.10.3",
      revision: "00f6c297e92a82c04a4ab507db0a61435650d7e8"
  license "MIT"
  head "https://github.com/abiosoft/colima.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "658b04899ad6ceb4399c7e0dbb77c6239a6a28cdff3a7409275f6cfb2034757c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4d388fa204e8a0caa266a048cbb0ead7cfd8dc7b5a7ccb0f6955f02e7e924a28"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "aa995e0f2fe5fac9cf833bdd8935cb2300911a0fa12fa53fadc5e4b891b73bac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b16a3728a2d0bab6d4048b0b5d827e22e6f65e87616565f9fab644aadb8fd70d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "010cf1f4021c06c2aca0c7d251cd6bd23aaeb55b06ae1e53650f38523b72d08b"
    sha256 cellar: :any,                 x86_64_linux:      "ed778d36c165e0f7cb06657e5ccca0d23b112c94330c675de41447d220aa24c7"
  end

  depends_on "go" => :build
  depends_on "lima"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    project = "github.com/abiosoft/colima"
    ldflags = %W[
      -X #{project}/config.appVersion=#{version}
      -X #{project}/config.revision=#{Utils.git_head}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/colima"

    generate_completions_from_executable(bin/"colima", shell_parameter_format: :cobra)
  end

  service do
    run [opt_bin/"colima", "start", "-f"]
    keep_alive successful_exit: true
    stop_timeout 60
    environment_variables PATH: std_service_path_env
    error_log_path var/"log/colima.log"
    log_path var/"log/colima.log"
    working_dir Dir.home
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/colima version 2>&1")
    assert_match "colima is not running", shell_output("#{bin}/colima status 2>&1", 1)
  end
end
