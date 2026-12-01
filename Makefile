SCRIPTS_DIR=./scripts
TESTS_DIR=./tests

.PHONY: add remove clean link check diff pull restore test

add:
	bash $(SCRIPTS_DIR)/add.bash
remove:
	bash $(SCRIPTS_DIR)/remove.bash
clean:
	bash $(SCRIPTS_DIR)/clean.bash
link:
	bash $(SCRIPTS_DIR)/link.bash
check:
	bash $(SCRIPTS_DIR)/link.bash --dry-run
diff:
	bash $(SCRIPTS_DIR)/diff.bash
pull:
	bash $(SCRIPTS_DIR)/pull.bash
restore:
	bash $(SCRIPTS_DIR)/restore.bash
test:
	bash $(TESTS_DIR)/run.bash
