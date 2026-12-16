require 'spec_helper'

describe 'aws-parallelcluster-environment::restore_home_shared_data' do
  for_all_oses do |platform, version|
    context "on #{platform}#{version}" do
      cached(:exec_tmp_dir) { '/FAKE_EXEC_TMP_DIR' }

      context 'on the head node' do
        cached(:chef_run) do
          runner = runner(platform: platform, version: version) do |node|
            node.override['cluster']['node_type'] = 'HeadNode'
            node.override['cluster']['exec_tmp_dir'] = exec_tmp_dir
          end
          runner.converge(described_recipe)
        end

        it 'copies the entries of the backup into /home' do
          is_expected.to run_bash('Restore /home').with_code(
            %r{find #{exec_tmp_dir}/home -mindepth 1 -maxdepth 1 -exec rsync -a --ignore-existing \{\} /home/ \\;\n}
          )
        end

        it 'does not apply the attributes of the backup directory to /home' do
          is_expected.to run_bash('Restore /home').with_code(satisfy { |code| !code.include?('--reference') })
          is_expected.to run_bash('Restore /home').with_code(satisfy { |code| !code.include?("rsync -a --ignore-existing #{exec_tmp_dir}/home/ /home") })
        end
      end

      %w(ComputeFleet LoginNode).each do |node_type|
        context "on a #{node_type}" do
          cached(:chef_run) do
            runner = runner(platform: platform, version: version) do |node|
              node.override['cluster']['node_type'] = node_type
              node.override['cluster']['exec_tmp_dir'] = exec_tmp_dir
            end
            runner.converge(described_recipe)
          end

          it 'does not restore /home' do
            is_expected.not_to run_bash('Restore /home')
          end
        end
      end
    end
  end
end
