class Yorkie < Formula
  desc "Document store for collaborative applications"
  homepage "https://yorkie.dev/"
  url "https://github.com/yorkie-team/yorkie/archive/refs/tags/v0.7.34.tar.gz"
  sha256 "f5f90dff2510c665fea93978386ff3e8363a748ee04342f47393076f22231f45"
  license "Apache-2.0"
  head "https://github.com/yorkie-team/yorkie.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "eafd7f2be590119603143c1c01e1b95676dd9b401b2a1379026c448a133b4323"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c48263f01e3c27e4aa39e44ffbd7946c184a6f8178de3bfe3bb69e097c9be8b2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1cb1f24013b1f34829c6dcb94bb9fe1598e59cdcda1c79e414d06c7f5063594b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "51053e7c01dd7823fc2b347dcf8c66be522766691b8e98f7a4c75cb3960a6dc9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "23622f2bf8e6f625f969803c6d5a0de5f751b21d7668f7b867798e9f9df60910"
    sha256 cellar: :any,                 x86_64_linux:      "eae3cbdd630adf4180777225f443b388ad1ccb3f73c32c2b7942b2360acab742"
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
