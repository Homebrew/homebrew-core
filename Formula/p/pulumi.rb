class Pulumi < Formula
  desc "Cloud native development platform"
  homepage "https://www.pulumi.com/"
  url "https://github.com/pulumi/pulumi.git",
      tag:      "v3.281.0",
      revision: "55377e805556a3f9466a72f118e6a7b5e67bbca6"
  license "Apache-2.0"
  head "https://github.com/pulumi/pulumi.git", branch: "master"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "564c03eaf92bdeaa832a1338e2cb87ed9080f21e54337ead9185c1ed44c11f5b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "879a7c5bdeeb2565e1239b13c6f7dea424537189a8fbd7aac3113f8ccea79f67"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a68baca905932493d18cdac9314487c0f4cb7cbd19aad56bfc65b5264a088aff"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c8fce5295e3c00f7a59e14aeb7f61dd07693b25970701fc526be0ca3134e7c8c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "21df7e088f1ec64ca6a27beeaad825543e1e0236ea63e55aae71ac2cc44c7bb6"
    sha256 cellar: :any,                 x86_64_linux:      "d768eca5fd187a46c935e6acaa25797a7752735249d18cc0672f502386788b7a"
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
