class Yorkie < Formula
  desc "Document store for collaborative applications"
  homepage "https://yorkie.dev/"
  url "https://github.com/yorkie-team/yorkie/archive/refs/tags/v0.7.33.tar.gz"
  sha256 "c4c2084e4e74c0887af5c1072c2785befec49797edb5f6377a73082489c8960a"
  license "Apache-2.0"
  head "https://github.com/yorkie-team/yorkie.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "77a791cf993813c4a550d423fc528631a5fa4d9b7be6f655b5498a0ebe231f25"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ff6ad127298bd4c269e602f42416914b45e16068b33af58982f289117bdbf982"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "188a9f162d9427a7bbbe73babe055a93f5c1e27d68a9d1ac52f4c4be5b7f2072"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "211d969286af689894719aab2669949be18098d5ebc6a698518ed27779db8ae2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c91ffcec1629602a0640b4327301f7f8d8a544a32301131deac43eec34ede877"
    sha256 cellar: :any,                 x86_64_linux:      "97600bbc29bc8a3180a21c95569acae3adf00ebe78a1591d5857b025cbba8945"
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
