sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"bookmanagement/test/integration/pages/AuthorList",
	"bookmanagement/test/integration/pages/AuthorObjectPage"
], function (JourneyRunner, AuthorList, AuthorObjectPage) {
    'use strict';

    var runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('bookmanagement') + '/test/flpSandbox.html#bookmanagement-tile',
        pages: {
			onTheAuthorList: AuthorList,
			onTheAuthorObjectPage: AuthorObjectPage
        },
        async: true
    });

    return runner;
});

