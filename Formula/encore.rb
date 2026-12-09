class Encore < Formula
  desc "Encore v2 CLI for building backend applications"
  homepage "https://encore.dev"
  license "MPL-2.0"

  # Keep the bundled libraries' @rpath IDs.  Everything in the archive loads
  # them by relative paths, and some (ICU's) have no header room for the
  # absolute IDs Homebrew would write instead.
  preserve_rpath

  release_version = "2.0.5"
  checksums = {
    "aarch64-apple-darwin" => "641079f838523fbf44cba212d6449df0231b514f6d335c035bf49b76172a1df8",
    "x86_64-apple-darwin" => "fd94778dddd1244cfa7a47934af342f12622ca07016aaa196b75b4225b065493",
    "aarch64-unknown-linux-gnu" => "0a95a85884366f8f27aeac8f32a5ab18e1e1cb6e9dfc12ab0b0ff05e57e8e0aa",
    "x86_64-unknown-linux-gnu" => "3275a3badf08ab84b8591c69bec5f61e57595ca8f6963529776adecc9797dc34",
  }

  arch = "aarch64"
  platform = "apple-darwin"
  on_intel do
    arch = "x86_64"
  end
  on_linux do
    platform = "unknown-linux-gnu"
  end
  target = "#{arch}-#{platform}"

  url "https://d2f391esomvqpi.cloudfront.net/v2/v#{release_version}/encore-#{target}.tar.gz"
  version release_version
  sha256 checksums.fetch(target)

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"bin/encore" => "encore"
    executable = bin/"encore"
    if quiet_system executable, "completion", "bash"
      generate_completions_from_executable(executable, "completion")
    end

    # `git push` to an encore:// remote runs git-remote-encore, which git
    # finds on PATH by that exact name, so only one formula can link it.
    # Another Encore formula's (v1's, or another channel's) pushes the same
    # way, so it is left in place; this formula's own, from the version being
    # upgraded, is replaced.
    linked = HOMEBREW_PREFIX/"bin/git-remote-encore"
    other_formula = linked.exist? && !linked.realpath.to_s.start_with?("#{HOMEBREW_CELLAR}/#{name}/")
    bin.install_symlink libexec/"bin/git-remote-encore" unless other_formula
  end

  def caveats
    <<~EOS
      Encore downloads its optional parts, such as the Postgres local databases
      run on and each language's runtime, when an app first needs them, and
      keeps them apart from this formula. To fetch what an app needs now, run
      in the app:
        encore component add
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/encore --version")
  end
end
