class Docker < Formula
  desc "Pack, ship and run any application as a lightweight container"
  homepage "https://www.docker.com/"
  url "https://github.com/docker/cli.git",
      tag:      "v29.10.2",
      revision: "57d3ebd50e85d419aea23dcbab0d012e0863e930"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/docker/cli.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)(?:[._-]ce)?$/i)
  end

  bottle do
    manifest_sha256 "4ceabded03b3e500c04fb17769c3db64ccebd15206e41c5fa01926cc1e2b1637"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b8c159f723a04cf57acb83d47fdbf2b729928f59f51689b0d713465bbbe4c14a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bb43be3349c8119b12e9fa471b8e6753f7d71143a78cb3e5d47698d34c138aca"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "29aba5ffc97fdf7d009a227760b89bd12c7cb4afbe6972b02f3212de1ed29909"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "71b7ddd6ebd11d2f80a68598e5a8100a50e132af41535a5865c794fedc8ef1bc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f56118e1447a58202d8846425d5f4aa00b33e242b55f2426a4bb561ed900daaf"
  end

  depends_on "go" => :build
  depends_on "go-md2man" => :build

  deny_network_access!

  def install
    ENV["CGO_ENABLED"] = OS.mac? ? "1" : "0"
    # TODO: Drop GOPATH when merged/released: https://github.com/docker/cli/pull/4116
    ENV["GOPATH"] = buildpath
    ENV["GO111MODULE"] = "auto"
    (buildpath/"src/github.com/docker").install_symlink buildpath => "cli"

    ldflags = [
      "-X", "github.com/docker/cli/cli/version.BuildTime=#{time.iso8601}",
      "-X", "github.com/docker/cli/cli/version.GitCommit=#{Utils.git_short_head}",
      "-X", "github.com/docker/cli/cli/version.Version=#{version}",
      "-X", "\"github.com/docker/cli/cli/version.PlatformName=Docker Engine - Community\""
    ]

    system "go", "build", *std_go_args(ldflags:), "github.com/docker/cli/cmd/docker"

    Pathname.glob("man/*.[1-8].md") do |md|
      section = md.to_s[/\.(\d+)\.md\Z/, 1]
      (man/"man#{section}").mkpath
      system "go-md2man", "-in=#{md}", "-out=#{man}/man#{section}/#{md.stem}"
    end

    generate_completions_from_executable(bin/"docker", "completion", shells: [:bash, :zsh, :fish, :pwsh])
  end

  def caveats
    on_linux do
      <<~EOS
        The daemon component is provided in a separate formula:
          brew install docker-engine
      EOS
    end
  end

  test do
    assert_match "Docker version #{version}", shell_output("#{bin}/docker --version")

    expected = "Client: Docker Engine - Community\n Version:    #{version}\n Context:    default\n Debug Mode: false\n\nServer:"
    assert_match expected, shell_output("#{bin}/docker info", 1)
  end
end
