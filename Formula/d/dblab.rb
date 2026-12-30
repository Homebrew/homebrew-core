class Dblab < Formula
  desc "Database client every command-line junkie deserves"
  homepage "https://dblab.app/"
  url "https://github.com/danvergara/dblab/archive/refs/tags/v0.57.0.tar.gz"
  sha256 "a934ec859c2015a8a984d73c074c604fe170bf446a5ea3f252e556caa0f8bda3"
  license "MIT"
  head "https://github.com/danvergara/dblab.git", branch: "main"

  bottle do
    manifest_sha256 "35a3fb85f6cc536fd36e1dd784a46e285a686bef699eb67828eac863f401c5ee"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2134209fd30621866bcc25a3d2bb1a3b287d7f166c2c4568618074150dbb98bd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2134209fd30621866bcc25a3d2bb1a3b287d7f166c2c4568618074150dbb98bd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2134209fd30621866bcc25a3d2bb1a3b287d7f166c2c4568618074150dbb98bd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "18c80a039c25f99743b6bd3ea9e8f185409516058502f6601f5bd5159900428a"
    sha256 cellar: :any,                 x86_64_linux:      "b8ee99fb26a08c3fb88264bc992be30a21659c2ca78e769422f20e3ce213e0ca"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")

    generate_completions_from_executable(bin/"dblab", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dblab --version")

    output = shell_output("#{bin}/dblab --url mysql://user:password@tcp\\(localhost:3306\\)/db 2>&1", 1)
    assert_match "connect: connection refused", output
  end
end
