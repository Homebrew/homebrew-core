class Pulumi < Formula
  desc "Cloud native development platform"
  homepage "https://www.pulumi.com/"
  url "https://github.com/pulumi/pulumi.git",
      tag:      "v3.280.0",
      revision: "357c057317e94837413c5f5b89f45964f5af480c"
  license "Apache-2.0"
  head "https://github.com/pulumi/pulumi.git", branch: "master"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "0e59d8ecfc33e0f7604869d9856a5ec12702bade9b1b6bc645487e1173a6ebfd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5886f1ac9adda41de438c5753ca9a8ff33d72e139dde079c7482ed63b84975e7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e56438e5a2e7331dc4ede9610b1174aa2b8d6f88ddf867a91cf5adb9864481f9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8e669a3d2499474c0d0ceca4abc1b5f88bf498b0c01706638f93a8b9875af4dc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4033c481accf7967b1c17707913899a72e0ab72e787d9788cd2aec2851f313de"
    sha256 cellar: :any,                 x86_64_linux:      "2ac92b6241a11118e506a9e7af97017442ce5ad018658b0925ec3144ba5365de"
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
