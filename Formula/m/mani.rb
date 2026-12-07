class Mani < Formula
  desc "CLI tool to help you manage repositories"
  homepage "https://manicli.com"
  url "https://github.com/alajmo/mani/archive/refs/tags/v0.35.1.tar.gz"
  sha256 "0530a2a00cd2aa67e6e7c248dee3d029c2a7669a1fc2bd6a935d32b62f914094"
  license "MIT"
  head "https://github.com/alajmo/mani.git", branch: "main"

  bottle do
    manifest_sha256 "941ac6dba58b9b01bbe1d7e24ddc7aa165e290d9275fc86267b4c9f6d13f4a04"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "56ab2084ba79da9952af61c2b54a47ebc32e25208b5db53e5c5fab3fef8aee02"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "56ab2084ba79da9952af61c2b54a47ebc32e25208b5db53e5c5fab3fef8aee02"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "56ab2084ba79da9952af61c2b54a47ebc32e25208b5db53e5c5fab3fef8aee02"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "69cecd558330eac9eaa3258681ee5db2ab5b453f28d7cc02d23918136ddb7793"
    sha256 cellar: :any,                 x86_64_linux:      "6602c184beaded96e08cc0212080ad1d6d5a67a064b6c4573349eb2c84a3a163"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/alajmo/mani/cmd.version=#{version}
      -X github.com/alajmo/mani/core/tui.version=#{version}
      -X github.com/alajmo/mani/cmd.commit=#{tap.user}
      -X github.com/alajmo/mani/cmd.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, tags: "netgo")
    generate_completions_from_executable(bin/"mani", shell_parameter_format: :cobra)
    system bin/"mani", "gen"
    man1.install "mani.1"
  end

  test do
    assert_match "Version: #{version}", shell_output("#{bin}/mani --version")

    (testpath/"mani.yaml").write <<~YAML
      projects:
        mani:
          url: https://github.com/alajmo/mani.git
          desc: CLI tool to help you manage repositories
          tags: [cli, git]

      tasks:
        git-status:
          desc: Show working tree status
          cmd: git status
    YAML

    system bin/"mani", "sync"
    assert_match "On branch main", shell_output("#{bin}/mani run git-status --tags cli")
  end
end
