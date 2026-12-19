class Mani < Formula
  desc "CLI tool to help you manage repositories"
  homepage "https://manicli.com"
  url "https://github.com/alajmo/mani/archive/refs/tags/v0.36.0.tar.gz"
  sha256 "932914d80945976fe6e33f00391ecd0da95ecc4618feb44a1c5166d68e107fe9"
  license "MIT"
  head "https://github.com/alajmo/mani.git", branch: "main"

  bottle do
    manifest_sha256 "6475ab2ffb0c80b783666b536f81bce7c0fffa0f0e6591a50a2291b7c3db6066"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "86d9c2e95273442bb241801b1cf35913f4da1253b0184b1e378def7839243f9b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "86d9c2e95273442bb241801b1cf35913f4da1253b0184b1e378def7839243f9b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "86d9c2e95273442bb241801b1cf35913f4da1253b0184b1e378def7839243f9b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "27ebba8c245a3a6ac3166833ed1f45eea0462fed6ee69cba1f23116893b5e983"
    sha256 cellar: :any,                 x86_64_linux:      "941555fa20b4eadaddcf8b2392ebd6b4c3eae153eb57452697a389cfdf9a2074"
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
