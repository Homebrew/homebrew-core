class MailDeduplicate < Formula
  include Language::Python::Virtualenv

  desc "CLI to deduplicate mails from mail boxes"
  homepage "https://kdeldycke.github.io/mail-deduplicate/"
  url "https://files.pythonhosted.org/packages/05/ed/d275eff89e5b62a5297c069f7aaba0aaa213a08f1412d67bc6032f413423/mail_deduplicate-9.7.2.tar.gz"
  sha256 "048fccdfc1ca999a091ac27e2697ea58f8ce86d2741d26eb56ccd6cbbc4eadaa"
  license "GPL-2.0-or-later"
  head "https://github.com/kdeldycke/mail-deduplicate.git", branch: "main"

  bottle do
    manifest_sha256 "28ea07f4f9e4a2716cc703594deba70a8c1a73aa574fb2ad10a8a39320f47704"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a49c1ad2c9aba0d3cdbb2a6c9f6a69106c011a8849ac073995994ac3b5a0ec1b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "df4a19c4bc69566e9603fd12f4dafe3e051f239ad517849a93f6cd4c131fa732"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f30f3105a394f3692cf7d68dff5d5802899581a3d222990e91c572dccc2a4d11"
    sha256 cellar: :any,                 arm64_linux:       "6955fc158574c3d7c6c759c410163279788db7e67bdae5d55144dc9b79f8d817"
    sha256 cellar: :any,                 x86_64_linux:      "6e69963fcd9cc7cf0008c8c08c6031e03297f0fd701741b03a9038d8a3c515c6"
  end

  depends_on "rust" => :build # for click_extra > uv_build
  depends_on "certifi" => :no_linkage
  depends_on "libyaml"
  depends_on "python@3.15"

  pypi_packages exclude_packages: "certifi"

  resource "bracex" do
    url "https://files.pythonhosted.org/packages/66/6f/95a6fcb1c430007cda4122c77aace4541fba297f08e2be791ab235a4c548/bracex-3.2.4.tar.gz"
    sha256 "c1e67eb59f81445dee15b2c588b7c81352b697cfbd6c4931a2943ea6b71eb5ea"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "click-extra" do
    url "https://files.pythonhosted.org/packages/f8/e3/59ccec0ba318598efc66827a9c90b83b313c3b51843c2e273a1f036eda52/click_extra-10.4.0.tar.gz"
    sha256 "592c101ba95e964f026316ce686005e5839d091bba393f04e5613719e6b0fd0c"
  end

  resource "cloup" do
    url "https://files.pythonhosted.org/packages/05/e2/d41446c6195eff0db3b671ddb202e39f42f9ea7c0dd15cd43fbf5cf0d7f7/cloup-4.0.0.tar.gz"
    sha256 "83b0870ee863bcc85129e40e1b208bcfdebe4cd2142e9ce1d0daf7d276cab038"
  end

  resource "extra-platforms" do
    url "https://files.pythonhosted.org/packages/99/37/5c2fde6d7c6036fd53144e63b37d8632314f791f3d681d3fcf0456d06292/extra_platforms-14.0.1.tar.gz"
    sha256 "c58c5cb5dab87ee907b977be403ed2fa2e923bdc27bd39c76c6b60c99ea0700c"
  end

  resource "tabulate" do
    url "https://files.pythonhosted.org/packages/46/58/8c37dea7bbf769b20d58e7ace7e5edfe65b849442b00ffcdd56be88697c6/tabulate-0.10.0.tar.gz"
    sha256 "e2cfde8f79420f6deeffdeda9aaec3b6bc5abce947655d17ac662b126e48a60d"
  end

  resource "tomlrt" do
    url "https://files.pythonhosted.org/packages/91/b7/008d6ccd7a4b4987616ab9ab4dcfb2a8b44e52e0b75ca9fcec616a901388/tomlrt-2.3.4.tar.gz"
    sha256 "00526a86d491c7945061f706be6773f750fe37fe2fed07e5cae57d76e657baff"
  end

  resource "wcmatch" do
    url "https://files.pythonhosted.org/packages/96/3a/fd5e95b2c1c04e3874682f9796d06f7389e2a95ab581177800ca17e785fa/wcmatch-12.0.4.tar.gz"
    sha256 "23fe77fbfa3fff9e46f0f4a3d1891065270596774bd6131bd2f973fb822242a1"
  end

  resource "wcwidth" do
    url "https://files.pythonhosted.org/packages/8e/da/d59374b2c893ae70a41fdb064637ccef218f25df8c67e5431a96708235d9/wcwidth-0.9.5.tar.gz"
    sha256 "713534e2ecb16e0fc39f19e0a5dda997da76d010953e9e8f803e7971f8accd80"
  end

  def install
    virtualenv_install_with_resources

    generate_completions_from_executable(bin/"mdedup", shell_parameter_format: :click)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mdedup --version")

    (testpath/"test_mail1.eml").write <<~EOS
      From: sender1@example.com
      To: recipient@example.com
      Subject: Test Email 1

      This is a test email 1.
    EOS

    (testpath/"test_mail2.eml").write <<~EOS
      From: sender2@example.com
      To: recipient@example.com
      Subject: Test Email 2

      This is a test email 2.
    EOS

    # Run mail-deduplicate to check functionality
    output = shell_output("#{bin}/mdedup --dry-run " \
                          "--export=#{testpath}/deduped_mail.mbox test_mail1.eml test_mail2.eml 2>&1")
    assert_match "DRY RUN: would have Copied 2/2 mails", output
  end
end
