const { Pool } = require('pg');
const config = require('./config/db-config');
const fs = require('fs');

if (process.env.PG_PASSWORD) {
	// Docker: settings come from the Compose file
	config.password = process.env.PG_PASSWORD;
	config.host = process.env.PG_HOST || config.host;
} else if (process.env.NODE_ENV === 'production') {
	// Kubernetes: remove once the old cluster is gone
	config.password = fs.readFileSync('/vault/secrets/pg_password').toString();
	config.host = '10.0.1.191';
}

// create the pool as a singleton
const pool = new Pool(config);


/**
 * Class that handles db interaction
 */
class DB {
	/**
	 * DB Constructor
	 */
	constructor () {
		this.pool = pool;
	}
}

module.exports = new DB();
