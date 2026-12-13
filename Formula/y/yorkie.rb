class Yorkie < Formula
  desc "Document store for collaborative applications"
  homepage "https://yorkie.dev/"
  url "https://github.com/yorkie-team/yorkie/archive/refs/tags/v0.7.32.tar.gz"
  sha256 "1f7d90e1abd13262c14be0255d8d5ebdcf0087b4bad71ab1f655d5e84b6f02a9"
  license "Apache-2.0"
  head "https://github.com/yorkie-team/yorkie.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b281518cfcad50b1d6fd1dee47899168583b6cc5e6744367c8e5ea03a64c5ce7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "abb32b51397eed3ad4d68aeef6ca7dd6aa74cd788693ac156bc22258fe3160b2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0c22e4451e04145456c9b99fe1c7e7ef24fb6983fe5beb1ce8b0eba90e58de4f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9c05bbaf61e2fe1e24ab176f746d6a3a9c057ff401e8e7c2aabd8a5743949f6d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e1b6f442a26702b95ecc120fd6c1667f01baf4f859fa7aa201352dffa3f79405"
    sha256 cellar: :any,                 x86_64_linux:      "1ece87d8b011a52b463b1b1dc27cd321b8c9c93787dfce61f9ff3519cdc5d0c5"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/yorkie-team/yorkie/internal/version.Version=#{version}
      -X github.com/yorkie-team/yorkie/internal/version.BuildDate=#{time.iso8601}
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/yorkie"

    generate_completions_from_executable(bin/"yorkie", shell_parameter_format: :cobra)
  end

  service do
    run opt_bin/"yorkie"
    run_type :immediate
    keep_alive true
    working_dir var
  end

  test do
    yorkie_pid = spawn bin/"yorkie", "server"
    # sleep to let yorkie get ready
    sleep 3
    system bin/"yorkie", "login", "-u", "admin", "-p", "admin", "--insecure"

    test_project = "test"
    output = shell_output("#{bin}/yorkie project create #{test_project} 2>&1")
    project_info = JSON.parse(output)
    assert_equal test_project, project_info.fetch("name")
  ensure
    # clean up the process before we leave
    Process.kill("HUP", yorkie_pid)
  end
end
