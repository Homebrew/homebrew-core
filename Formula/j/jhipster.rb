class Jhipster < Formula
  desc "Generate, develop and deploy Spring Boot + Angular/React applications"
  homepage "https://www.jhipster.tech/"
  url "https://registry.npmjs.org/generator-jhipster/-/generator-jhipster-9.5.0.tgz"
  sha256 "64dcdae805fe39194b735f9dc14a5f4f8094a4e15c2d9d8c63bcd3619efb6fae"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "62af082b65f724ad5df69c5c23632cd995e6c737a2052615fedc3e95654c3e99"
    sha256 cellar: :any,                 arm64_golden_gate: "5eb4e6e9fed211ac451ff0876ad528945997e752ea2996bbd88b1302432b83ef"
    sha256 cellar: :any,                 arm64_tahoe:       "5eb4e6e9fed211ac451ff0876ad528945997e752ea2996bbd88b1302432b83ef"
    sha256 cellar: :any,                 arm64_sequoia:     "5eb4e6e9fed211ac451ff0876ad528945997e752ea2996bbd88b1302432b83ef"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dc7955dfd2eb00316207b590338a3211c73ac95f74caaba2f56580878459496c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d869e66b2203d295e6f685a80de66421073e29dd73756f6ff477342d067df0a6"
  end

  depends_on "node"
  depends_on "openjdk"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install libexec.glob("bin/*")
    bin.env_script_all_files libexec/"bin", Language::Java.overridable_java_home_env
  end

  test do
    output = shell_output("#{bin}/jhipster info 2>&1")
    assert_match "JHipster configuration not found", output
    assert_match "execution is complete", output

    assert_match version.to_s, shell_output("#{bin}/jhipster --version")
  end
end
