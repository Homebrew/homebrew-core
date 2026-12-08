class Yorkie < Formula
  desc "Document store for collaborative applications"
  homepage "https://yorkie.dev/"
  url "https://github.com/yorkie-team/yorkie/archive/refs/tags/v0.7.30.tar.gz"
  sha256 "553c8b831b7657fbeb9b87d15f58d38c5b1a8dede48c4a39c94d9b9fb2bb142c"
  license "Apache-2.0"
  head "https://github.com/yorkie-team/yorkie.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "f3e8d770b142924996ee3bd920e0b2777aec6226b71330f9677a99420c57c2ac"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f50dd0ace83fc57b6370f12b19bf77f665261d9e52acea339d9f4c7147c85233"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "442bf45cfd8e1639d01d9242733cd17857aa5aece9194009d4b427a4fdac7cf0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2eb4560b840d00331da3fafaaf60a9a7271000fb7f80eab5a24e51c88015ece4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f4e8ef106f0aeabc34d9ef053dbff5cae6cf0c266f61908e5087bf0ada10291e"
    sha256 cellar: :any,                 x86_64_linux:      "f7391d60c82c07d6e58624c84da68990bdf9d00d10fc9522fe34bec2aec070a0"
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
