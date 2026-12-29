class CucumberRuby < Formula
  desc "Cucumber for Ruby"
  homepage "https://cucumber.io"
  url "https://github.com/cucumber/cucumber-ruby/archive/refs/tags/v12.0.1.tar.gz"
  sha256 "ebac70bfd680cff836f93586d9ced050197a71f7e67638a9401ccf41f5be2ce9"
  license "MIT"
  revision 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e92d956ed1afba826322dc5c38ed68760000bf64ea32dd5c283c56464347facb"
    sha256 cellar: :any, arm64_golden_gate: "62e86a4f95a5ff64143fb5db683ce48dbc760ce9ee05922635ac3d8597dbdc5f"
    sha256 cellar: :any, arm64_tahoe:       "f9f2324165901e771492a4c3a885c417dbc96cce3ba82dd38c0555c958f04ee3"
    sha256 cellar: :any, arm64_sequoia:     "0a4fbae1051742ae70f3c62bfdd3f08b7eef02cc92c0fb17fed79fd70c017b63"
    sha256 cellar: :any, arm64_linux:       "a3881bd80aa0b8e54f2fa2d1145f3e77cd66efff4b6e50e9bcda716953fd6550"
    sha256 cellar: :any, x86_64_linux:      "24f84d98c8fd5bee0258469783c2e8b4ad3a257a21ce3219ce6fd924e5f8d14a"
  end

  depends_on "pkgconf" => :build
  depends_on "ruby"

  uses_from_macos "libffi"

  # Runtime dependencies of cucumber
  # List with `gem install --explain cucumber -v #{version}`
  # https://rubygems.org/gems/cucumber/versions/#{version}/dependencies

  resource "memoist3" do
    url "https://rubygems.org/downloads/memoist3-1.0.0.gem"
    sha256 "686e42402cf150a362050c23143dc57b0ef88f8c344943ff8b7845792b50d56f"
  end

  resource "ffi" do
    url "https://rubygems.org/gems/ffi-1.17.4.gem"
    sha256 "bcd1642e06f0d16fc9e09ac6d49c3a7298b9789bcb58127302f934e437d60acf"
  end

  resource "sys-uname" do
    url "https://rubygems.org/gems/sys-uname-1.5.1.gem"
    sha256 "784d7e6491b0393c25cbbe5ac38324ac7be9fda083a6094832648af669386d7b"
  end

  resource "multi_test" do
    url "https://rubygems.org/gems/multi_test-2.0.0.gem"
    sha256 "5fe1bf72a3b6f65ebeb0ee5c62c6fbd4cf4e180f06e7213f02ac60847ca094e7"
  end

  resource "mini_mime" do
    url "https://rubygems.org/gems/mini_mime-1.1.5.gem"
    sha256 "8681b7e2e4215f2a159f9400b5816d85e9d8c6c6b491e96a12797e798f8bccef"
  end

  resource "logger" do
    url "https://rubygems.org/gems/logger-1.7.0.gem"
    sha256 "196edec7cc44b66cfb40f9755ce11b392f21f7967696af15d274dde7edff0203"
  end

  resource "diff-lcs" do
    url "https://rubygems.org/gems/diff-lcs-2.0.0.gem"
    sha256 "708a5d52ec2945b50f8f53a181174aa1ef2c496edf81c05957fe956dabb363d5"
  end

  resource "cucumber-messages" do
    url "https://rubygems.org/gems/cucumber-messages-34.2.1.gem"
    sha256 "1de715dfeaa237939b8ab008987d3fbf3118ba32a86d844fd1503396ecc5bf7e"
  end

  resource "cucumber-query" do
    url "https://rubygems.org/gems/cucumber-query-16.1.1.gem"
    sha256 "96f75ee07c892d21046ac699fb3879abab0686991af1a10a6f73ef0565b7134f"
  end

  resource "cucumber-html-formatter" do
    url "https://rubygems.org/gems/cucumber-html-formatter-24.2.0.gem"
    sha256 "6edc50730e459f9bfea0b0dadfaf4f4066d7083094382ac0d703926414c9cce0"
  end

  resource "bigdecimal" do
    url "https://rubygems.org/gems/bigdecimal-4.0.1.gem"
    sha256 "8b07d3d065a9f921c80ceaea7c9d4ae596697295b584c296fe599dd0ad01c4a7"
  end

  resource "cucumber-cucumber-expressions" do
    url "https://rubygems.org/gems/cucumber-cucumber-expressions-20.1.0.gem"
    sha256 "6cc4b5880ba1c3991292579d0451af0f44814f5a1a13d7823317a09705eb15d4"
  end

  resource "cucumber-tag-expressions" do
    url "https://rubygems.org/gems/cucumber-tag-expressions-11.0.1.gem"
    sha256 "ead62a1c6bb613de1f5469975a9dd11ba2ced7322a6c8837cdde9db33dcbeac5"
  end

  resource "cucumber-gherkin" do
    url "https://rubygems.org/gems/cucumber-gherkin-42.0.1.gem"
    sha256 "427efa1996770fd91a6e860e3f2e8b644108682256f4189db494fe85f4595e2f"
  end

  resource "cucumber-core" do
    url "https://rubygems.org/gems/cucumber-core-20.0.0.gem"
    sha256 "15034c5f268e5311342d59679fb6310584db7e06e1c7a922c9138cd028dae292"
  end

  resource "cucumber-ci-environment" do
    url "https://rubygems.org/gems/cucumber-ci-environment-13.0.0.gem"
    sha256 "f1c110943e07f72124b43c50c98d96016a77141a4bd45ebee0b8c877d8c264fb"
  end

  resource "builder" do
    url "https://rubygems.org/gems/builder-3.3.0.gem"
    sha256 "497918d2f9dca528fdca4b88d84e4ef4387256d984b8154e9d5d3fe5a9c8835f"
  end

  resource "base64" do
    url "https://rubygems.org/gems/base64-0.3.0.gem"
    sha256 "27337aeabad6ffae05c265c450490628ef3ebd4b67be58257393227588f5a97b"
  end

  deny_network_access!

  def install
    ENV["GEM_HOME"] = libexec
    resources.each do |r|
      system "gem", "install", r.cached_download, "--ignore-dependencies",
             "--no-document", "--install-dir", libexec
    end
    system "gem", "build", "cucumber.gemspec"
    system "gem", "install", "--ignore-dependencies", "cucumber-#{version}.gem"
    bin.install libexec/"bin/cucumber"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    assert_match(/creating\s+features/, shell_output("#{bin}/cucumber --init"))
    assert_path_exists testpath/"features"
  end
end
