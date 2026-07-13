import time

from django.core.management.base import BaseCommand
from django.db import connections
from django.db.utils import OperationalError


class Command(BaseCommand):
    help = "Block until the default database accepts connections."

    def add_arguments(self, parser):
        parser.add_argument("--retries", type=int, default=60)
        parser.add_argument("--delay", type=float, default=1.0)

    def handle(self, *args, **options):
        self.stdout.write("Waiting for database...")
        for attempt in range(1, options["retries"] + 1):
            try:
                connections["default"].ensure_connection()
            except OperationalError:
                self.stdout.write(f"  database unavailable (attempt {attempt}), retrying...")
                time.sleep(options["delay"])
            else:
                self.stdout.write(self.style.SUCCESS("Database available."))
                return
        self.stderr.write(self.style.ERROR("Database did not become available in time."))
