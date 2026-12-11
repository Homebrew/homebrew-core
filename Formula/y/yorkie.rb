class Yorkie < Formula
  desc "Document store for collaborative applications"
  homepage "https://yorkie.dev/"
  url "https://github.com/yorkie-team/yorkie/archive/refs/tags/v0.7.31.tar.gz"
  sha256 "7a5e22161b319fd4df11720c88f8cf3844348a72996ed67761153e8f21c59373"
  license "Apache-2.0"
  head "https://github.com/yorkie-team/yorkie.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7b07fca6e5ead64a874e4c6c59a65b5abdc9c437a4ccdd1b4ce7bb88481ccdfe"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dc9c6bfa739609dc1a28c0771f84df8ef3af2543021c8e4bbaf442b75025935e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9f80576ce1a4293eccff20624cd2c697954192f718312a11d730a69569fe3807"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e7edcf819e433087fb390b5315ffa2a8b7b64290e5480e74feb334c822f4ecb3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "92964428ccf3edf05a3fd9e2eff3b9d3c5dee0fe2cdd06e023865985a536f14b"
    sha256 cellar: :any,                 x86_64_linux:      "ede1e46bd014c24cf7a744ee78925e026b69db8da0396cdda162d5214cbdf1a0"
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
