class Pulumi < Formula
  desc "Cloud native development platform"
  homepage "https://www.pulumi.com/"
  url "https://github.com/pulumi/pulumi.git",
      tag:      "v3.282.0",
      revision: "563a2a1219ca7a14525becc9372604919c1c92f7"
  license "Apache-2.0"
  head "https://github.com/pulumi/pulumi.git", branch: "master"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "4156a23b4a881d8ae752ba0d390af6f00016a0f897f8f0b48f096086b2537279"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0a379f04e18ae0a16d9ca1905d44983eb0c6ea9ec70f1183e901270cf37a1c52"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4a5121358f3b01f1f9848482e578173de75c80786021f563613835b615901174"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e44a2b905cc00ab7b040764b5abfe1dc6d3c3b8c375860f3e7be7d061007f387"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7d362af6485a03d6f9bf385b8da6ab5f5ec6901bf063ffd5476c90a8979843a0"
    sha256 cellar: :any,                 x86_64_linux:      "1a2e7621b3b8686b129d55fa4824d3733112643a747c47e4f0d28f0f793e102f"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    cd "./sdk" do
      system "go", "mod", "download"
    end

    cd "./pkg" do
      system "go", "mod", "download"
    end

    system "make", "brew"

    bin.install Dir["#{ENV["GOPATH"]}/bin/pulumi*"]

    # Install shell completions
    generate_completions_from_executable(bin/"pulumi", "gen-completion")
  end

  test do
    ENV["PULUMI_ACCESS_TOKEN"] = "local://"
    ENV["PULUMI_HOME"] = testpath

    (testpath/"template/Pulumi.yaml").write <<~YAML
      name: ${PROJECT}
      description: ${DESCRIPTION}
      runtime: nodejs
      template:
        description: minimal test template
    YAML
    (testpath/"template/index.ts").write "console.log(\"hi\");\n"

    assert_match "Your new project is ready to go!",
                 shell_output("#{bin}/pulumi new #{testpath}/template --generate-only --force --yes")
    assert_path_exists testpath/"index.ts"
  end
end
