class Gobackup < Formula
  desc "CLI tool for backup your databases, files to cloud storages"
  homepage "https://gobackup.github.io"
  url "https://github.com/gobackup/gobackup/archive/refs/tags/v3.1.2.tar.gz"
  sha256 "c3000b2b8625674231c829494f054c2bcd114a2caa4f175c821a945fcb47778d"
  license "MIT"
  head "https://github.com/gobackup/gobackup.git", branch: "main"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "0fcf43eecae6fd8b110ca3eadb82afaf9b3b50231587c28fbb5297e33854eac5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7f7772fee326191101c7bdca465d48d00f012001a49a5e51896bcd4af4a1fbd6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "435cfbc95548a8162a7faac19578bf405d21a5e8755cd1fe289533194b407d05"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "622ade52b628024419d3a80fb061169324b7484542335539dbc2b34aade10a48"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "55c2aa79691fb5acee3cefc132573e42fc5d957541896cb3e7025470bef4bb7e"
    sha256 cellar: :any,                 x86_64_linux:      "680bef514886d8823828d4d3ad4ac8b34e2ac9e406f7b70c3f9505fb0bd9eca6"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  deny_network_access!

  def fetch
    cd "web" do
      system "npm", "install", *std_npm_args(prefix: false)
    end
    system "go", "mod", "download"
  end

  def install
    revision = build.head? ? version.commit : version

    cd "web" do
      system "npm", "run", "build"
    end
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{revision}")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gobackup -v")

    config_file = testpath/"gobackup.yml"
    config_file.write <<~YAML
      models:
        test:
          storages:
            local:
              type: local
              path: #{testpath}/backups
          archive:
            includes:
              - #{config_file}
    YAML

    out = shell_output("#{bin}/gobackup perform -c #{config_file}").chomp
    assert_match "succeeded", out
    tar_files = Dir.glob("#{testpath}/backups/*.tar")
    assert_equal 1, tar_files.length
  end
end
