class Pulumi < Formula
  desc "Cloud native development platform"
  homepage "https://www.pulumi.com/"
  url "https://github.com/pulumi/pulumi.git",
      tag:      "v3.283.0",
      revision: "7642fa4892ea3fea59d47b1d54c40b87c85d41e2"
  license "Apache-2.0"
  head "https://github.com/pulumi/pulumi.git", branch: "master"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "1f43719f18fe5382de4d54691a1d789bd8604db00dd0c92e00b8a406e602eb67"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cbbf9cd1a5f22bc6b7d181e652f16fe41d841b79ba8461fcffb2fccb744803b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b6473ec2364f771bf8bf65724491da5cf877a202553da87d63a373426e34a889"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "95bccfa1b79761a1bfb6afc26ebfbd2b8e7f71eb638418217408f1c5b96b09e4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a40637208ee6e897a0ca6eb288a427e8ff7107e6a1b7076fb0b2be55d69f3e40"
    sha256 cellar: :any,                 x86_64_linux:      "2e176eb5e4b19189b3e9e8b76b72ca10ab74a3e5edbb9818819d9355708abf0b"
  end

  depends_on "go" => :build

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
